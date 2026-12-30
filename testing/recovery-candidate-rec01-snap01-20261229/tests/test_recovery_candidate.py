"""Synthetic subprocess regressions for REC-01 and SNAP-01; no Java/network."""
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
world=Path('beta' if Path('trial.json').exists() else 'trial')
world.mkdir(exist_ok=True)
(world/'level.dat').write_bytes(b'initial synthetic bytes')
if mode=='stubborn':
 signal.signal(signal.SIGTERM,signal.SIG_IGN)
 while True:time.sleep(.1)
if mode!='no-ready':
 if mode=='stale-ack':print('[00:00:00 INFO]: Saved the game',flush=True)
 print('[00:00:00 INFO]: Done (0.01s)! For help, type "help"',flush=True)
for line in sys.stdin:
 cmd=line.strip()
 if cmd=='save-all flush':
  ignore=mode in ('ignore-both','stale-ack') or (mode=='ignore-restore' and Path.cwd().name=='restore-check')
  if not ignore:
   (world/'level.dat').write_bytes(b'saved synthetic bytes')
   print('[00:00:01 INFO]: Saved the game',flush=True)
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
        for mode, accepted in [('nominal',True),('ignore-both',False),
                ('ignore-restore',False),('no-ready',False),
                ('first-nonzero',False),('second-nonzero',False),
                ('stale-ack',False),('stubborn',False)]:
            os.environ['GEAEX_FIXTURE_MODE'] = mode
            destination = root / ('rehearsal-' + mode)
            row = case('REC01-' + mode, accepted,
                       lambda d=destination: rehearse.main([str(fake),str(origin),str(d)], timeouts=limits))
            if mode=='stubborn':
                case('nonresponsive-bound-under-2s', True,
                     lambda: managed.require(row['seconds'] < 2, 'Exceeded synthetic timeout bound'))
            case('no-running-marker-' + mode, True,
                 lambda d=destination: managed.require(not list(d.rglob('.running')), 'Stale running marker'))

        os.environ['GEAEX_FIXTURE_MODE'] = 'nominal'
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

    output=ROOT/'evidence/recovery-candidate'
    output.mkdir(parents=True,exist_ok=True)
    data={'scope':'synthetic Python subprocess/filesystem; no Java, Paper, Windows or production execution',
          'passed':sum(r['pass'] for r in results),'failed':sum(not r['pass'] for r in results),
          'cases':results}
    (output/'results.json').write_text(json.dumps(data,indent=2)+'\n')
    print(json.dumps({k:v for k,v in data.items() if k!='cases'}))
    return int(data['failed']!=0)


if __name__=='__main__':
    raise SystemExit(main())
