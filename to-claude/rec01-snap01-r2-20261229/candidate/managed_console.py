"""Bounded save/stop for supervised, managed local rehearsals.

Receipts check local log/session consistency, not process provenance: the session
id is not bound to process-produced output, and a writer can forge both files.
Native use requires the real Java executable directly, with no launcher wrapper;
termination controls the direct child only. Native rerun and Windows validation
remain owed. Synthetic tests deliberately substitute a Python fixture process.
"""
from contextlib import contextmanager
from pathlib import Path
import hashlib
import json
import math
import os
import queue
import re
import subprocess
import threading
import time
import uuid

STATE = '.recovery-session.json'
LOCK = '.recovery-operation.lock'


def digest(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def require(value, message):
    if not value:
        raise ValueError(message)


def atomic_json(path, data):
    temporary = path.with_name(path.name + '.' + uuid.uuid4().hex + '.tmp')
    try:
        with temporary.open('x', encoding='utf-8', newline='\n') as stream:
            json.dump(data, stream, sort_keys=True)
            stream.write('\n')
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(temporary, path)
    finally:
        temporary.unlink(missing_ok=True)


@contextmanager
def exclusive(base):
    """Shared start/backup lock; stale locks require operator review."""
    path = Path(base) / LOCK
    token = uuid.uuid4().hex
    with path.open('x', encoding='ascii') as stream:
        stream.write(token)
    try:
        yield
    finally:
        if path.is_file() and path.read_text('ascii') == token:
            path.unlink()


def message(line):
    text = line.decode('utf-8', errors='replace').strip()
    return re.sub(r'^\[[^\r\n]*\]:\s*', '', text)


def save_ack(text):
    """Accept the legacy response or Paper's one exact system-chat wrapper.

    Only the save gate uses this normalization; readiness is unchanged. Do not
    accept a substring, repeated wrapper, player chat or a completion suffix.
    """
    return text.removeprefix('System chat: ') == 'Saved the game'


class Console:
    def __init__(self, command, base):
        self.base = Path(base)
        self.events = queue.Queue()
        self.log = (self.base / 'operator.log').open('ab')
        self.log_offset = self.log.tell()
        self.process = None
        try:
            self.process = subprocess.Popen(command, cwd=self.base,
                stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT)
        except BaseException:
            self.log.close()
            raise
        self.reader = threading.Thread(target=self._read, daemon=True)
        self.reader.start()

    def _read(self):
        try:
            for line in iter(self.process.stdout.readline, b''):
                self.log.write(line)
                self.log.flush()
                self.events.put(line)
        finally:
            self.events.put(None)

    def until(self, predicate, timeout, label):
        end = time.monotonic() + timeout
        while True:
            remaining = end - time.monotonic()
            if remaining <= 0:
                raise TimeoutError(label)
            try:
                line = self.events.get(timeout=remaining)
            except queue.Empty:
                raise TimeoutError(label) from None
            if line is None:
                raise RuntimeError('Process exited before ' + label)
            if predicate(message(line)):
                return

    def send(self, text):
        require(self.process.poll() is None, 'Process already exited')
        self.process.stdin.write((text + '\n').encode('utf-8'))
        self.process.stdin.flush()

    def end(self, grace):
        if self.process.poll() is None:
            self.process.terminate()
            try:
                self.process.wait(timeout=grace)
            except subprocess.TimeoutExpired:
                self.process.kill()
                self.process.wait(timeout=grace)
        self.reader.join(timeout=grace)
        require(not self.reader.is_alive(), 'Output reader did not stop')
        self.process.stdin.close()
        self.process.stdout.close()
        self.log.close()


def managed_run(base, command, ready_callback=None, *, ready_timeout=300,
                save_timeout=30, stop_timeout=60, kill_grace=2):
    """Require readiness, a post-request save response, then clean process exit.

    ready_callback may run a bounded smoke probe or await the operator's stop
    flag. The shutdown phase has its own independent, bounded deadlines.
    The untagged response cannot exclude a delayed earlier-command ack (F1).
    """
    base = Path(base).resolve(strict=True)
    for value in (ready_timeout, save_timeout, stop_timeout, kill_grace):
        require(isinstance(value, (int, float)) and not isinstance(value, bool)
                and math.isfinite(value) and 0 < value <= 600, 'Invalid timeout')
    with exclusive(base):
        require(not any((base / name).is_symlink() for name in
                        ('.running', '.stop', STATE, 'operator.log')),
                'Managed state and logs must be regular paths')
        require(not (base / '.running').exists(), 'An existing managed run needs review')
        require(not (base / '.stop').exists(), 'Review stale stop request')
        session = uuid.uuid4().hex
        state = {'schema': 1, 'session': session, 'state': 'starting',
                 'ready': False, 'saved': False, 'exit_code': None}
        atomic_json(base / STATE, state)
        with (base / '.running').open('x', encoding='ascii') as marker:
            marker.write(session)
        console = None
        try:
            console = Console(command, base)
            state['state'] = 'running'
            atomic_json(base / STATE, state)
            console.until(lambda text: bool(re.fullmatch(
                r'Done \([0-9.]+s\)! For help, type "help"', text)),
                ready_timeout, 'readiness')
            state['ready'] = True
            if ready_callback:
                try:
                    ready_callback(console)
                except KeyboardInterrupt:
                    pass
            # Discard unsolicited old lines before issuing this command. Only
            # this process's stdout is examined; old operator.log text is not.
            while True:
                try:
                    console.events.get_nowait()
                except queue.Empty:
                    break
            console.send('save-all flush')
            console.until(save_ack, save_timeout, 'save completion')
            state['saved'] = True
            console.send('stop')
            code = console.process.wait(timeout=stop_timeout)
            require(code == 0, 'Nonzero process exit')
            console.end(kill_grace)
            state.update(state='clean-stopped', exit_code=code,
                         log_sha256=digest(base / 'operator.log'))
            atomic_json(base / STATE, state)
            return state
        except BaseException:
            state['state'] = 'failed'
            if console:
                try:
                    console.end(kill_grace)
                finally:
                    state['exit_code'] = console.process.poll()
            atomic_json(base / STATE, state)
            raise
        finally:
            if console is None or console.process.poll() is not None:
                (base / '.running').unlink(missing_ok=True)
                (base / '.stop').unlink(missing_ok=True)


def clean_state(base):
    """Check a supervised receipt's consistency; this is not provenance proof.

    Missing/stale logs fail, but an operator with write access can forge a log
    and matching receipt. Unmanaged processes must be excluded by the operator.
    """
    base = Path(base)
    require(not any((base / p).exists() for p in ('.running', '.stop')),
            'Managed process or stop request still present')
    state = json.loads((base / STATE).read_text('utf-8'))
    require(type(state.get('schema')) is int and state['schema'] == 1,
            'Unknown session receipt')
    require(bool(re.fullmatch(r'[0-9a-f]{32}', state.get('session', ''))),
            'Missing managed session identity')
    require(state.get('state') == 'clean-stopped' and state.get('ready') is True
            and state.get('saved') is True and type(state.get('exit_code')) is int
            and state['exit_code'] == 0, 'No successful managed save and stop')
    require(state.get('log_sha256') == digest(base / 'operator.log'),
            'Log changed after the clean session')
    return state
