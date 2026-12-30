"""REC-01 candidate: isolated clean-world rehearsal with bounded save/stop.

The marker is a filesystem sentinel. It verifies archive persistence, not
Minecraft player inventory, balances or game-engine state.
"""
from pathlib import Path
import hashlib
import json
import shutil
import sys
import uuid
import zipfile
from managed_console import managed_run, require


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def boot(folder, java, timeouts):
    settings = (folder / 'server.properties').read_text().splitlines()
    for line in ['server-port=25587', 'server-ip=127.0.0.1', 'white-list=true',
                 'online-mode=true', 'enable-rcon=false', 'enable-query=false',
                 'enforce-whitelist=true']:
        require(line in settings and sum(s.startswith(line.split('=')[0] + '=')
                for s in settings) == 1, 'Unsafe setting: ' + line)
    require(json.loads((folder / 'whitelist.json').read_text()) == [],
            'Expected empty allowlist')
    require(not list((folder / 'plugins').glob('*.jar')), 'Plugins are excluded')
    command = [java, '-Xms240M', '-Xmx980M', '-XX:ActiveProcessorCount=2',
        '-XX:+UseSerialGC', '-XX:TieredStopAtLevel=1', '-XX:ReservedCodeCacheSize=96M',
        '-Dfile.encoding=UTF-8', '-Dterminal.jline=false', '-Dterminal.ansi=false',
        '-jar', 'paper.jar', 'nogui']
    receipt = managed_run(folder, command, **timeouts)
    require((folder / 'trial/level.dat').is_file(), 'Missing persisted world file')
    print(folder.name, 'ready, save acknowledged, exit', receipt['exit_code'], flush=True)


def main(argv=None, *, timeouts=None):
    args = list(sys.argv[1:] if argv is None else argv)
    if len(args) != 3:
        raise SystemExit('Usage: python rehearse.py JAVA_PATH PAPER_SOURCE NEW_DIRECTORY')
    require(__debug__, 'Run without optimization so validation stays enabled')
    java, source, destination = args
    origin = Path(source).resolve(strict=True)
    target = Path(destination).resolve()
    require(origin not in target.parents and target != origin,
            'Keep rehearsal outside your source folder')
    require(any(line.strip() == 'eula=true' for line in
                (origin / 'eula.txt').read_text().splitlines()),
            'Supply an existing installation with accepted terms')
    require((origin / 'paper.jar').is_file(), 'Missing local Paper runtime')
    target.mkdir()
    trial = target / 'rehearsal'
    trial.mkdir()
    for name in ['versions', 'libraries', 'cache']:
        if (origin / name).is_dir():
            shutil.copytree(origin / name, trial / name)
    for name in ['paper.jar', 'eula.txt']:
        shutil.copyfile(origin / name, trial / name)
    shutil.copyfile(Path(__file__).with_name('server.properties.example'),
                    trial / 'server.properties')
    (trial / 'whitelist.json').write_text('[]')
    (trial / 'plugins/bStats').mkdir(parents=True)
    (trial / 'plugins/bStats/config.yml').write_text('enabled: false\n')
    marker = Path('trial/data/rec01-filesystem-marker.json')
    (trial / marker).parent.mkdir(parents=True)
    (trial / marker).write_text(json.dumps({'sentinel': uuid.uuid4().hex}) + '\n')
    marker_hash = digest(trial / marker)
    boot(trial, java, timeouts or {})
    require(digest(trial / marker) == marker_hash, 'Filesystem marker changed')
    names = ['trial', 'trial_nether', 'trial_the_end', 'server.properties',
             'whitelist.json', 'ops.json', 'banned-ips.json', 'banned-players.json',
             'config', 'bukkit.yml', 'spigot.yml']
    paths = []
    for name in names:
        item = trial / name
        for path in (list(item.rglob('*')) if item.is_dir() else [item]):
            require(not path.is_symlink(), 'No symlinks in rehearsal backup')
            if path.is_file() and path.name != 'session.lock':
                paths.append(path)
    archive_path = target / 'rehearsal-backup.zip'
    with zipfile.ZipFile(archive_path, 'x', compression=zipfile.ZIP_DEFLATED) as archive:
        for path in paths:
            archive.write(path, path.relative_to(trial))
    restore = target / 'restore-check'
    restore.mkdir()
    with zipfile.ZipFile(archive_path) as archive:
        require(archive.testzip() is None, 'Backup CRC failure')
        archive.extractall(restore)  # Self-created archive from checked relative paths.
    for path in paths:
        require(digest(path) == digest(restore / path.relative_to(trial)),
                'Restored file mismatch')
    require(digest(restore / marker) == marker_hash, 'Restored marker mismatch')
    for name in ['versions', 'libraries', 'cache', 'plugins']:
        if (trial / name).is_dir():
            shutil.copytree(trial / name, restore / name)
    for name in ['paper.jar', 'eula.txt']:
        shutil.copyfile(trial / name, restore / name)
    boot(restore, java, timeouts or {})
    require(digest(restore / marker) == marker_hash, 'Marker changed after restore boot')
    print('PASS managed boot/save/stop, byte-exact restore and filesystem marker; '
          'gameplay state remains outside this test', flush=True)
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
