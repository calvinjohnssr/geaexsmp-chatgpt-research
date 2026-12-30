"""Start only a prepared local copy. Use stop.py in a second terminal."""
from prepare import *
import time,subprocess,socket,urllib.request,sys
def verify(d):
 m=load(d/'trial.json')
 s=(d/'server.properties').read_text().splitlines()
 for line in ['server-ip=127.0.0.1','server-port=25591','online-mode=true','enable-rcon=false','enable-query=false','management-server-enabled=false','level-name=beta','max-players='+str(m['cap']),'white-list='+str(m['allow']).lower(),'enforce-whitelist='+str(m['allow']).lower()]:
  check(line in s and sum(t.startswith(line.split('=')[0]+'=') for t in s)==1,'Check '+line)
 check(load(d/'ops.json')==[],'Default trial must have empty operators')
 if m['local']:check(m['allow'] and not m['bridge'],'Local default must be allowlisted with bridge off')
 wanted={};lock=load(HERE/'runtime.lock.json')
 for k,v in lock.items():
  if v['group']=='bridge' and not m['bridge']:continue
  check(sha(d/k)==v['sha256'],'Wrong dependency '+k)
  if k.startswith('plugins/'):wanted[Path(k).name]=True
 if m['fixture']:
  check(m['local'] and m['allow'] and sha(d/'plugins/LabBuyer.jar')==m['fixture'],'Local-only fixture changed')
  wanted['LabBuyer.jar']=True
 check(set(wanted)=={x.name for x in (d/'plugins').glob('*.jar')},'Review plugin list')
 check(not list((d/'plugins/update').glob('*.jar')),'Remove pending updates before a trial')
 if m['bridge']:
  allow=(d/'plugins/Geyser-Spigot/config.yml').read_text()
  check('  address: 127.0.0.1' in allow.splitlines() and '    mode: builtin' in allow.splitlines(),'Check private bridge')
 cfg=(d/'plugins/GeaexInventorySync/config.yml').read_text()
 for line in ["bind-address: '127.0.0.1'","port: 18761","cors-origin: 'http://127.0.0.1:18760'","  website-url: 'http://127.0.0.1:18760/'",'legacy-player-routes: false','legacy-link-redeem: false']:
  check(line in cfg.splitlines(),'Review local sync boundary')
 check(all('127.0.0.1' in l for l in cfg.splitlines() if '://' in l),'Non-local URL')
 return re.search(r"(?m)^secret: '([0-9a-f]{64})'$",cfg)[1]
def smoke(d,key):
 req=urllib.request.Request('http://127.0.0.1:18761/api/market/config',headers={'Authorization':'Bearer '+key})
 with urllib.request.build_opener(urllib.request.ProxyHandler({})).open(req,timeout=5) as r:
  data=json.load(r)
 check(data.get('economyAvailable') is True and float(data.get('feePercent',-1))==5,'Local market not ready')
 print('Confirmed local economy and 5% test fee.',flush=True)
def start(d,java,smoketest):
 from managed_console import managed_run
 d=d.resolve(strict=True);key=verify(d)
 offset=[None]
 for port in [25591,18761]:
  with socket.socket() as s:s.bind(('127.0.0.1',port))
 def ready(console):
  offset[0]=console.log_offset
  if smoketest:
   time.sleep(6);smoke(d,key)
  else:
   while not (d/'.stop').exists():
    check(console.process.poll() is None,'Process exited before managed stop')
    time.sleep(.2)
 args=[str(java),'-Xms240M','-Xmx1100M','-XX:ActiveProcessorCount=2','-XX:+UseSerialGC','-XX:TieredStopAtLevel=1','-Dfile.encoding=UTF-8','-Dterminal.jline=false','-Dterminal.ansi=false','-jar','paper.jar','nogui']
 managed_run(d,args,ready,ready_timeout=240)
 if smoketest:
  with (d/'operator.log').open('rb') as log:log.seek(offset[0]);text=log.read()
  check(b'joined the game' not in text,'Inspect test result')
 print('Stopped after observed save acknowledgement and clean process exit.',flush=True)
if __name__=='__main__':
 cli=argparse.ArgumentParser(description=__doc__);cli.add_argument('directory',type=Path);cli.add_argument('java',type=Path);cli.add_argument('--smoke',action='store_true')
 a=cli.parse_args();start(a.directory,a.java,a.smoke)
