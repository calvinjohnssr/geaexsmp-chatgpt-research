"""Create a new loopback trial, without importing any server data. Python 3.11+."""
from pathlib import Path
import hashlib, shutil, json, secrets, re, uuid, argparse, os
HERE=Path(__file__).resolve().parent
def check(value,reason):
 if not value: raise ValueError(reason)
def sha(p):
 with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def load(p):return json.loads(p.read_text('utf-8-sig'))
def build(source,dest,acceptance,plan=None):
 source=source.resolve(strict=True);dest=dest.resolve()
 check(not dest.exists() and source not in dest.parents and HERE not in dest.parents,'Choose a new, separate directory')
 check(acceptance.is_file() and 'eula=true' in acceptance.read_text('utf-8-sig').splitlines(),'Supply an acceptance file valid for this installation')
 local=plan is None
 conf=load(plan or HERE/'plan.json')
 if local:
  cap=3;allow=True;roster=[];bridge=False
 else:
  for k in ['host_label','player_cap','audience','reset_policy','rollback_owner','operator_roster']:
   check(k in conf and str(conf[k]).strip() and conf[k] is not None and 'AUSTIN_CONFIRM_' not in str(conf[k]),'Resolve '+k)
  check(isinstance(conf['operator_roster'],list),'Operator roster must be a list for manual review')
  cap=conf['player_cap'];check(type(cap)==int and 1<=cap<=10000,'Invalid cap')
  check(conf['audience'] in ['allowlist','open'],'Use allowlist or open')
  allow=conf['audience']=='allowlist'
  roster=conf['confirmed_players'];bridge=conf['bridge']
  check(type(bridge)==bool and type(roster)==list,'Check bridge and confirmed player list')
  for row in roster:
   check(set(row)=={'name','uuid'} and re.fullmatch(r'[.]?[a-zA-Z0-9_]{1,16}',row['name']) and str(uuid.UUID(row['uuid']))==row['uuid'],'Use verified names and UUIDs only')
  check(len({r['uuid'] for r in roster})==len(roster),'Repeated identity')
 locked=load(HERE/'runtime.lock.json')
 for name,meta in locked.items():
  entry=source/name
  check(entry.resolve().is_relative_to(source),'Unexpected dependency path')
  if meta['group']=='bridge' and not bridge:continue
  check(entry.is_file() and entry.stat().st_size==meta['size'] and sha(entry)==meta['sha256'],'Dependency mismatch: '+name)
 dest.mkdir(parents=True)
 for name,meta in locked.items():
  entry=source/name
  if meta['group']=='bridge' and not bridge and not entry.exists():continue
  target=dest/('optional' if meta['group']=='bridge' and not bridge else '.')/name
  check(target.resolve().is_relative_to(dest),'Unsafe path')
  check(sha(entry)==meta['sha256'],'Optional module mismatch')
  target.parent.mkdir(parents=True,exist_ok=True)
  shutil.copyfile(entry,target);check(sha(target)==meta['sha256'],'Copy verification failed')
 def put(k,value):
  f=dest/k;f.parent.mkdir(parents=True,exist_ok=True)
  with f.open('x',encoding='utf8',newline='\n') as stream:stream.write(value.rstrip()+'\n')
 put('eula.txt','eula=true')
 put('server.properties',f'''server-ip=127.0.0.1
server-port=25591
online-mode=true
white-list={str(allow).lower()}
enforce-whitelist={str(allow).lower()}
enforce-secure-profile=true
enable-rcon=false
enable-query=false
enable-jmx-monitoring=false
management-server-enabled=false
enable-command-block=false
accepts-transfers=false
hide-online-players=true
log-ips=false
spawn-protection=16
pvp=false
allow-flight=false
motd=GEAEX isolated trial / game credits only
level-name=beta
level-type=minecraft:normal
generate-structures=true
gamemode=survival
difficulty=normal
player-idle-timeout=20
max-players={cap}
view-distance=6
simulation-distance=4
pause-when-empty-seconds=-1''')
 put('whitelist.json',json.dumps(roster,indent=2))
 for name in ['ops','banned-players','banned-ips']:put(name+'.json','[]')
 put('plugins/bStats/config.yml','enabled: false')
 put('plugins/faststats/config.properties','enabled=false')
 (dest/'plugins/Essentials/userdata').mkdir(parents=True,exist_ok=True)
 put('plugins/Essentials/config.yml',"""starting-balance: 0
currency-symbol: ' credits'
currency-symbol-suffix: true
economy-log-enabled: true
teleport-safety: true
update-check: false""")
 put('plugins/GeaexInventorySync/config.yml',f"""bind-address: '127.0.0.1'
port: 18761
secret: '{secrets.token_hex(32)}'
admin-secret: '{secrets.token_hex(32)}'
cors-origin: 'http://127.0.0.1:18760'
full-sync-interval-seconds: 10
legacy-player-routes: false
legacy-link-redeem: false
marketplace:
  enabled: true
  sales-fee-percent: 5.0
  currency-symbol: 'credits '
  website-url: 'http://127.0.0.1:18760/'""")
 if bridge:
  put('plugins/Geyser-Spigot/config.yml',"""bedrock:
  address: 127.0.0.1
  port: 19291
  clone-remote-port: false
  transport: nethernet
  webrtc-port: 19291
  signaling:
    mode: builtin
    advertise-addresses: ["127.0.0.1"]
    stun-discovery: false
java:
  auth-type: floodgate
log-player-ip-addresses: false
enable-metrics: false
config-version: 12""")
  put('plugins/floodgate/config.yml','username-prefix: "."\nplayer-link:\n  enabled: false\n  enable-global-linking: false')
 put('.gitignore','*')
 put('trial.json',json.dumps({'local':local,'bridge':bridge,'cap':cap,'allow':allow,'fixture':False},indent=2))
 print('Prepared private trial. No listener has been started.')
if __name__=='__main__':
 cli=argparse.ArgumentParser(description=__doc__)
 for k in ('source','dest','acceptance'):cli.add_argument(k,type=Path)
 cli.add_argument('--plan',type=Path)
 args=cli.parse_args();build(args.source,args.dest,args.acceptance,args.plan)

