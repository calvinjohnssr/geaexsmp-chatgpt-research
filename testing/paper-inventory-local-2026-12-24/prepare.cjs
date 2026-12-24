'use strict';
const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto');
const root=path.resolve(__dirname,'../../work/paper');
if(fs.existsSync(root))throw Error('Refusing to overwrite an existing lab');
const files=process.argv.slice(2);
const expected=['7b1ede07ecd07adea3b6fa1f6438a4e05c9ad7884306f9f91529e702be66c425','e2ceb472699711c4d18473ecc51d649d2e4ad463f31165db55ef543d58b566b6'];
if(files.length!==2)throw Error('Supply the Paper and plugin JAR paths, in that order');
const jars=files.map((f,i)=>{const v=fs.readFileSync(f);if(crypto.createHash('sha256').update(v).digest('hex')!==expected[i])throw Error('Unexpected JAR digest');return v});
fs.mkdirSync(path.dirname(root),{recursive:true});fs.mkdirSync(root);
const put=(name,data)=>fs.writeFileSync(path.join(root,name),data,{flag:'wx',mode:0o600});
fs.mkdirSync(path.join(root,'plugins/GeaexInventorySync'),{recursive:true});
put('paper.jar',jars[0]);put('plugins/geaex-inventory-sync-1.0.0.jar',jars[1]);
put('server.properties',`server-ip=127.0.0.1
server-port=25585
online-mode=true
white-list=true
enable-query=false
enable-rcon=false
management-server-enabled=false
motd=GEAEX LOCAL INVENTORY LAB
view-distance=4
simulation-distance=3
max-players=3
spawn-protection=0
level-name=lab-world
level-type=minecraft:flat
generator-settings={"biome":"minecraft:plains","layers":[{"block":"minecraft:bedrock","height":1},{"block":"minecraft:dirt","height":2},{"block":"minecraft:grass_block","height":1}]}
generate-structures=false
gamemode=creative
difficulty=peaceful
`);
put('plugins/GeaexInventorySync/config.yml',`bind-address: '127.0.0.1'
port: 18748
secret: '${crypto.randomBytes(32).toString('hex')}'
admin-secret: '${crypto.randomBytes(32).toString('hex')}'
cors-origin: 'http://127.0.0.1:18747'
full-sync-interval-seconds: 10
legacy-player-routes: false
legacy-link-redeem: false
marketplace:
  enabled: true
  website-url: 'http://127.0.0.1:18747/'
`);
console.log('Prepared private Paper directory at',root,'Review Minecraft EULA before starting.');
