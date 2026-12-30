"""Session-bound, locked cold snapshots. Candidate; managed test copies only."""
from prepare import *
from managed_console import exclusive, clean_state, LOCK
import sys
import zipfile
import tempfile


def contents(base):
    paths = []
    for path in base.rglob('*'):
        check(not path.is_symlink() and path.resolve().is_relative_to(base),
              'Links are not supported')
        if path.is_file() and path.name not in ('session.lock', LOCK):
            paths.append(path)
    return {p.relative_to(base).as_posix(): sha(p) for p in sorted(paths)}


def offline(base):
    check((base / 'trial.json').is_file() and (base / 'beta/level.dat').is_file(),
          'Expected a generated trial')
    return clean_state(base)


def backup(base, archive_path):
    base = base.resolve(strict=True)
    archive_path = archive_path.resolve()
    check(not archive_path.is_relative_to(base) and not archive_path.exists(),
          'Choose a new archive outside the trial')
    with exclusive(base):
        before = offline(base)
        files = contents(base)
        check('SHA256.json' not in files, 'Unexpected manifest')
        handle, name = tempfile.mkstemp(prefix='.snapshot-', suffix='.partial',
                                       dir=archive_path.parent)
        os.close(handle)
        temporary = Path(name)
        try:
            with zipfile.ZipFile(temporary, 'w', compression=zipfile.ZIP_DEFLATED,
                                 compresslevel=1) as archive:
                for relative in files:
                    archive.write(base / relative, relative)
                archive.writestr('SHA256.json', json.dumps(files, sort_keys=True))
            check(offline(base) == before and contents(base) == files,
                  'Source changed during snapshot')
            with zipfile.ZipFile(temporary) as archive:
                check(archive.testzip() is None, 'Archive CRC failure')
                for relative, expected in files.items():
                    with archive.open(relative) as stream:
                        check(hashlib.file_digest(stream, 'sha256').hexdigest() == expected,
                              'Archive member hash mismatch')
            # Atomic publish without replacing an archive another process made.
            os.link(temporary, archive_path)
        finally:
            temporary.unlink(missing_ok=True)
    print('Private managed snapshot verified:', len(files),
          'files. Archive SHA256', sha(archive_path))


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        check(key not in result, 'Duplicate manifest key')
        result[key] = value
    return result


def restore(archive_path, base, expected):
    base = base.resolve()
    check(not base.exists() and sha(archive_path) == expected,
          'Require a new target and trusted archive hash')
    with zipfile.ZipFile(archive_path) as archive:
        files = json.loads(archive.read('SHA256.json'), object_pairs_hook=unique_object)
        check(isinstance(files, dict), 'Invalid manifest')
        names = archive.namelist()
        check(len(names) == len(files) + 1 and len(set(names)) == len(names)
              and set(names) == set(files) | {'SHA256.json'}, 'Unexpected entries')
        for relative, value in files.items():
            check(isinstance(relative, str) and relative and not Path(relative).is_absolute()
                  and not any(x in relative for x in ['\\', ':', '..'])
                  and (base / relative).resolve().is_relative_to(base), 'Invalid file name')
            check(re.fullmatch(r'[0-9a-f]{64}', value or '') is not None,
                  'Invalid member digest')
            check(Path(relative).name not in (LOCK, '.running', '.stop'),
                  'Archive carries a live managed marker')
        base.mkdir(parents=True)
        for relative in files:
            path = base / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            with archive.open(relative) as source, path.open('xb') as destination:
                shutil.copyfileobj(source, destination)
    check(contents(base) == files, 'Restore mismatch')
    offline(base)
    print('Restored and verified', len(files), 'files in a separate directory.')


if __name__ == '__main__':
    args = sys.argv
    if len(args) == 4 and args[1] == 'backup':
        backup(Path(args[2]), Path(args[3]))
    elif len(args) == 5 and args[1] == 'restore':
        restore(Path(args[2]), Path(args[3]), args[4])
    else:
        raise SystemExit('snapshot.py backup STOPPED_TRIAL NEW_ZIP | restore ZIP NEW_TRIAL TRUSTED_SHA256')
