from pathlib import Path
import shutil,sys,subprocess,threading,hashlib,zipfile,time,json
if len(sys.argv)!=4:
    raise SystemExit("Usage: python rehearse.py JAVA_PATH PAPER_SOURCE NEW_DIRECTORY")
if not __debug__: raise SystemExit('Run without optimization so validation stays enabled.')
origin=Path(sys.argv[2]).resolve(strict=True)
c=Path(sys.argv[3]).resolve()
if origin in c.parents or c==origin:raise SystemExit('Keep rehearsal outside your source folder')
if not any(line.strip()=='eula=true' for line in (origin/'eula.txt').read_text().splitlines()):raise SystemExit('Supply an existing local Paper installation with accepted terms')
if not (origin/'paper.jar').is_file():raise SystemExit('Missing local Paper runtime')
c.mkdir()
trial=c/'rehearsal'
trial.mkdir()
def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
for name in ['versions','libraries','cache']:
    if (origin/name).is_dir():shutil.copytree(origin/name,trial/name)
for name in ['paper.jar','eula.txt']:
    shutil.copyfile(origin/name,trial/name)
shutil.copyfile(Path(__file__).with_name('server.properties.example'),trial/'server.properties')
(trial/'whitelist.json').write_text('[]')
(trial/'plugins/bStats').mkdir(parents=True)
(trial/'plugins/bStats/config.yml').write_text('enabled: false\n')
def boot(folder):
    settings=(folder/'server.properties').read_text().splitlines()
    for x in ['server-port=25587','server-ip=127.0.0.1','white-list=true','online-mode=true','enable-rcon=false','enable-query=false','enforce-whitelist=true']:
        if x not in settings:raise ValueError(x)
    assert json.loads((folder/'whitelist.json').read_text())==[]
    assert not list((folder/'plugins').glob('*.jar'))
    args=[sys.argv[1],'-Xms240M','-Xmx980M','-XX:ActiveProcessorCount=2','-XX:+UseSerialGC','-XX:TieredStopAtLevel=1','-XX:ReservedCodeCacheSize=96M','-Dfile.encoding=UTF-8','-Dterminal.jline=false','-Dterminal.ansi=false','-jar','paper.jar','nogui']
    p=subprocess.Popen(args,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,cwd=folder)
    def request_stop():
        if p.poll() is None:
            p.stdin.write(b'stop\n')
            p.stdin.flush()
    alarm=threading.Timer(300,request_stop)
    alarm.start()
    ready=False
    try:
        with (folder/'boot.log').open('wb') as out:
            for line in p.stdout:
                out.write(line);out.flush()
                if b'Done (' in line and b'For help' in line and not ready:
                    ready=True
                    print(folder.name,'booted',flush=True)
                    p.stdin.write(b'list\nsave-all flush\nstop\n')
                    p.stdin.flush()
    finally:alarm.cancel()
    assert p.wait()==0 and ready
    assert (folder/'trial/level.dat').exists()
    print(folder.name,'stopped',flush=True)
boot(trial)
paths=[f for item in ['trial','trial_nether','trial_the_end','server.properties','whitelist.json','ops.json','banned-ips.json','banned-players.json','config','bukkit.yml','spigot.yml'] for f in (list((trial/item).rglob('*')) if (trial/item).is_dir() else [trial/item]) if f.is_file() and f.name!='session.lock']
archive=c/'rehearsal-backup.zip'
with zipfile.ZipFile(archive,'x',compression=zipfile.ZIP_DEFLATED) as z:
    for f in paths:z.write(f,f.relative_to(trial))
restore=c/'restore-check'
restore.mkdir()
with zipfile.ZipFile(archive) as z:
    assert z.testzip() is None
    z.extractall(restore)
for f in paths:assert digest(f)==digest(restore/f.relative_to(trial))
print('restored',len(paths),'files with matching SHA256',flush=True)
for name in ['versions','libraries','cache','plugins']:
    if (trial/name).is_dir():shutil.copytree(trial/name,restore/name)
for name in ['paper.jar','eula.txt']:shutil.copyfile(trial/name,restore/name)
boot(restore)
print('PASS clean Java boot, flush, stop, restore and reload',flush=True)
