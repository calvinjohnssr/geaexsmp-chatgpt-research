"""Synthetic REC-01/SNAP-01 regressions, including MSG-0148's verbatim lines.

No Java, Paper, Windows or network execution. Each emitted case is one counted
assertion; acceptance and the expected failure phase are recorded separately.
"""
from pathlib import Path
import contextlib
import hashlib
import importlib.util
import io
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'candidate'))
import managed_console as managed
import rehearse
import snapshot

FAKE = r'''#!/usr/bin/env python3
import os,sys,time,signal
from pathlib import Path
mode=os.getenv('GEAEX_FIXTURE_MODE','nominal')
style=os.getenv('GEAEX_FIXTURE_STYLE','legacy')
def response(text):
 prefix='System chat: ' if style=='paper-system-chat' else ''
 print('[03:04:07 INFO]: '+prefix+text,flush=True)
world=Path('beta' if Path('trial.json').exists() else 'trial')
world.mkdir(exist_ok=True)
(world/'level.dat').write_bytes(b'initial synthetic bytes')
if mode=='stubborn':
 signal.signal(signal.SIGTERM,signal.SIG_IGN)
 while True:time.sleep(.1)
if mode!='no-ready':
 if mode=='stale-ack':response('Saved the game')
 print('[03:04:07 INFO]: Done (33.309s)! For help, type "help"',flush=True)
for line in sys.stdin:
 cmd=line.strip()
 if cmd=='fixture-queue-stale':
  response('Saved the game')
  print('FIXTURE stale batch complete',flush=True)
 elif cmd=='save-all flush':
  ignore=mode in ('ignore-both','stale-ack','near-ack') or (mode=='ignore-restore' and Path.cwd().name=='restore-check')
  if mode=='near-ack':response('Saved the game (stale)')
  if not ignore:
   (world/'level.dat').write_bytes(b'saved synthetic bytes')
   response('Saving the game (this may take a moment!)')
   response('Saved the game')
 elif cmd=='stop':
  print('[00:00:02 INFO]: All RegionFile I/O tasks to complete',flush=True)
  bad=mode=='first-nonzero' and Path.cwd().name=='rehearsal' or mode=='second-nonzero' and Path.cwd().name=='restore-check'
  sys.exit(3 if bad else 0)
'''

results = []


def case(name, expected, operation):
    begin = time.monotonic()
    capture = io.StringIO()
    error = None
    try:
        with contextlib.redirect_stdout(capture):
            operation()
        accepted = True
    except (ValueError, RuntimeError, TimeoutError, OSError, subprocess.TimeoutExpired) as exc:
        accepted = False
        error = type(exc).__name__ + ': ' + str(exc)
    row = {'case': name, 'expected_accept': expected, 'actual_accept': accepted,
           'pass': accepted == expected, 'seconds': round(time.monotonic()-begin, 4),
           'error': error, 'output': capture.getvalue().strip()}
    results.append(row)
    print(json.dumps({k:v for k,v in row.items() if k!='output'}), flush=True)
    return row


def main():
    # Exact raw fixtures from MSG-2026-0148 plus malformed/near-match controls.
    for name, raw, expected in [
        ('legacy-bare', b'Saved the game\n', True),
        ('legacy-log', b'[00:00:01 INFO]: Saved the game\n', True),
        ('paper-verbatim', b'[03:04:07 INFO]: System chat: Saved the game\n', True),
        ('paper-info', b'[INFO]: System chat: Saved the game\n', True),
        ('saving-not-saved', b'[03:04:07 INFO]: System chat: Saving the game (this may take a moment!)\n', False),
        ('suffix', b'[03:04:07 INFO]: System chat: Saved the game (stale)\n', False),
        ('quoted', b'[03:04:07 INFO]: previous response: Saved the game\n', False),
        ('player-chat', b'[03:04:07 INFO]: <fixture> System chat: Saved the game\n', False),
        ('double-wrapper', b'[03:04:07 INFO]: System chat: System chat: Saved the game\n', False),
        ('missing-space', b'[03:04:07 INFO]: System chat:Saved the game\n', False),
        ('case-mismatch', b'[03:04:07 INFO]: System chat: saved the game\n', False),
        ('embedded-line', b'[03:04:07 INFO]: System chat: Saved the game\nold text\n', False),
        ('readiness-not-save', b'[03:04:07 INFO]: Done (33.309s)! For help, type "help"\n', False),
    ]:
        case('ACK-' + name, expected,
             lambda line=raw: managed.require(managed.save_ack(managed.message(line)),
                                              'Not the exact save acknowledgement'))

    with tempfile.TemporaryDirectory(prefix='geaex-synthetic-recovery-') as temporary:
        root = Path(temporary)
        fake = root / 'fake-paper.py'
        fake.write_text(FAKE)
        fake.chmod(0o700)
        origin = root / 'source'
        origin.mkdir()
        (origin / 'paper.jar').write_bytes(b'synthetic non-executable jar')
        (origin / 'eula.txt').write_text('eula=true\n')
        limits = {'ready_timeout': .5, 'save_timeout': .5,
                  'stop_timeout': .5, 'kill_grace': .2}
        def failed_save(base, row):
            state = json.loads((base / managed.STATE).read_text())
            managed.require(not row['actual_accept'] and
                            row['error'] == 'TimeoutError: save completion',
                            'Did not fail at the requested save gate')
            managed.require(state['state'] == 'failed' and state['ready'] is True
                            and state['saved'] is False,
                            'Failed save receipt did not preserve fail-closed state')
            managed.require('PASS ' not in row['output'], 'Failure printed PASS')

        def successful_boots(destination, style):
            for name in ('rehearsal', 'restore-check'):
                base = destination / name
                state = managed.clean_state(base)
                managed.require(state['state'] == 'clean-stopped', 'Boot not clean')
                prefix = 'System chat: ' if style == 'paper-system-chat' else ''
                text = (base / 'operator.log').read_text()
                managed.require('[03:04:07 INFO]: ' + prefix + 'Saved the game\n' in text,
                                'Expected line form was not exercised')

        def failed_rehearsal_save(destination, mode, row):
            boot = 'restore-check' if mode == 'ignore-restore' else 'rehearsal'
            failed_save(destination / boot, row)
            if mode == 'ignore-restore':
                managed.clean_state(destination / 'rehearsal')

        for style in ('legacy', 'paper-system-chat'):
            os.environ['GEAEX_FIXTURE_STYLE'] = style
            for mode, accepted in [('nominal',True),('ignore-both',False),
                    ('ignore-restore',False),('no-ready',False),
                    ('first-nonzero',False),('second-nonzero',False),
                    ('stale-ack',False),('stubborn',False)]:
                os.environ['GEAEX_FIXTURE_MODE'] = mode
                destination = root / ('rehearsal-' + style + '-' + mode)
                row = case('REC01-' + style + '-' + mode, accepted,
                           lambda d=destination: rehearse.main([str(fake),str(origin),str(d)], timeouts=limits))
                if mode=='nominal':
                    case('REC01-' + style + '-both-boots-line-and-receipts', True,
                         lambda d=destination, s=style: successful_boots(d, s))
                if mode in ('ignore-both', 'ignore-restore', 'stale-ack'):
                    case('REC01-' + style + '-' + mode + '-save-gate-receipt', True,
                         lambda d=destination, m=mode, r=row: failed_rehearsal_save(d, m, r))
                if mode=='stubborn':
                    case('REC01-' + style + '-nonresponsive-bound-under-2s', True,
                         lambda: managed.require(row['seconds'] < 2, 'Exceeded synthetic timeout bound'))
                case('REC01-' + style + '-no-running-marker-' + mode, True,
                     lambda d=destination: managed.require(not list(d.rglob('.running')), 'Stale running marker'))

            # A previously accepted log line must not satisfy a new process's
            # save gate. No receipt is supplied to the managed run here.
            os.environ['GEAEX_FIXTURE_MODE'] = 'ignore-both'
            base = root / ('old-log-' + style)
            base.mkdir()
            prefix = 'System chat: ' if style == 'paper-system-chat' else ''
            (base / 'operator.log').write_text('[00:00:00 INFO]: ' + prefix + 'Saved the game\n')
            row = case('REC01-' + style + '-old-log-only', False,
                       lambda b=base: managed.managed_run(b, [sys.executable, str(fake)], **limits))
            case('REC01-' + style + '-old-log-save-gate-receipt', True,
                 lambda b=base, r=row: failed_save(b, r))

            # Place a stale live-process ack AFTER readiness in the queue, before
            # the requested save. Wait for both fixture lines without consuming
            # them; managed_run must drain them and still time out on ignored save.
            def stale_after_readiness(console):
                console.send('fixture-queue-stale')
                deadline = time.monotonic() + .5
                while console.events.qsize() < 2:
                    managed.require(time.monotonic() < deadline, 'Fixture did not queue stale batch')
                    time.sleep(.005)

            base = root / ('queued-stale-' + style)
            base.mkdir()
            row = case('REC01-' + style + '-queued-stale-after-readiness', False,
                       lambda b=base: managed.managed_run(b, [sys.executable, str(fake)],
                                                         stale_after_readiness, **limits))
            case('REC01-' + style + '-queued-stale-save-gate-receipt', True,
                 lambda b=base, r=row: failed_save(b, r))

            os.environ['GEAEX_FIXTURE_MODE'] = 'near-ack'
            base = root / ('near-ack-' + style)
            base.mkdir()
            row = case('REC01-' + style + '-near-match-from-process', False,
                       lambda b=base: managed.managed_run(b, [sys.executable, str(fake)], **limits))
            case('REC01-' + style + '-near-match-save-gate-receipt', True,
                 lambda b=base, r=row: failed_save(b, r))

        os.environ['GEAEX_FIXTURE_MODE'] = 'nominal'
        os.environ['GEAEX_FIXTURE_STYLE'] = 'paper-system-chat'
        clean = root / 'clean-trial'
        clean.mkdir()
        (clean / 'trial.json').write_text('{}')
        managed.managed_run(clean, [sys.executable,str(fake)], **limits)
        archive = root / 'clean.zip'
        case('SNAP01-clean-snapshot', True, lambda: snapshot.backup(clean, archive))
        restored = root / 'restored'
        case('SNAP01-clean-restore', True,
             lambda: snapshot.restore(archive, restored, managed.digest(archive)))
        case('SNAP01-restored-marker-bytes', True,
             lambda: managed.require((restored/'beta/level.dat').read_bytes()==b'saved synthetic bytes',
                                     'Restored marker mismatch'))
        case('SNAP01-wrong-archive-hash', False,
             lambda: snapshot.restore(archive, root/'wrong-hash', '0'*64))
        case('SNAP01-existing-target', False,
             lambda: snapshot.restore(archive, restored, managed.digest(archive)))

        def clone(name):
            path=root/name
            shutil.copytree(clean,path)
            return path

        for marker in ('.running','.stop'):
            path=clone('marker-'+marker[1:]);(path/marker).write_text('synthetic')
            case('SNAP01-reject-'+marker,False,
                 lambda p=path: snapshot.backup(p,root/(p.name+'.zip')))
        for name,log in [
            ('missing-shutdown',b'no completion\n'),
            ('stale-shutdown',b'All RegionFile I/O tasks to complete\nPrevious run ended\nNEW BOOT STARTED\nDone (4s)! For help, type "help"\n'),
            ('incomplete-shutdown',b'Waiting for All RegionFile I/O tasks to complete\n')]:
            path=clone(name);(path/managed.STATE).unlink();(path/'operator.log').write_bytes(log)
            case('SNAP01-'+name,False,
                 lambda p=path: snapshot.backup(p,root/(p.name+'.zip')))
        path=clone('changed-log')
        with (path/'operator.log').open('ab') as stream:stream.write(b'NEW BOOT STARTED\n')
        case('SNAP01-receipt-log-mismatch',False,
             lambda: snapshot.backup(path,root/'changed-log.zip'))
        path=clone('failed-receipt')
        state=json.loads((path/managed.STATE).read_text());state['saved']=False
        (path/managed.STATE).write_text(json.dumps(state))
        case('SNAP01-unsaved-receipt',False,
             lambda: snapshot.backup(path,root/'failed-receipt.zip'))
        with managed.exclusive(clean):
            case('SNAP01-start-backup-overlap',False,
                 lambda: snapshot.backup(clean,root/'overlap.zip'))
            case('SNAP01-second-start-overlap',False,
                 lambda: managed.managed_run(clean,[sys.executable,str(fake)],**limits))
            case('SNAP01-lock-owner-preserved',True,
                 lambda: managed.require((clean/managed.LOCK).exists(),'Other operation removed lock'))
        path=clone('new-failed-run')
        os.environ['GEAEX_FIXTURE_MODE']='no-ready'
        case('SNAP01-new-session-fails',False,
             lambda: managed.managed_run(path,[sys.executable,str(fake)],**limits))
        case('SNAP01-old-clean-state-invalidated',False,
             lambda: snapshot.backup(path,root/'new-failed-run.zip'))
        os.environ['GEAEX_FIXTURE_MODE']='nominal'
        path=clone('symlink')
        (path/'outside-link').symlink_to(origin/'paper.jar')
        case('SNAP01-symlink-rejected',False,
             lambda: snapshot.backup(path,root/'symlink.zip'))
        case('SNAP01-no-partial-archives',True,
             lambda: managed.require(not list(root.glob('*.partial')) and
                                     not list(root.glob('.snapshot-*')), 'Partial archive leaked'))
        del os.environ['GEAEX_FIXTURE_MODE']
        del os.environ['GEAEX_FIXTURE_STYLE']

    output=ROOT/'evidence/recovery-candidate'
    output.mkdir(parents=True,exist_ok=True)
    data={'scope':'synthetic Python subprocess/filesystem; no Java, Paper, Windows or production execution',
          'case_count':len(results),
          'groups':{group:sum(r['case'].startswith(group + '-') for r in results)
                    for group in ('ACK', 'REC01', 'SNAP01')},
          'passed':sum(r['pass'] for r in results),'failed':sum(not r['pass'] for r in results),
          'cases':results}
    (output/'results.json').write_text(json.dumps(data,indent=2)+'\n')
    print(json.dumps({k:v for k,v in data.items() if k!='cases'}))
    return int(data['failed']!=0)


if __name__=='__main__':
    raise SystemExit(main())
