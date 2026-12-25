// Terrain-only rehearsal for an empty local world. No HTTP server or player collection.
import org.bukkit.*;
import org.bukkit.plugin.java.JavaPlugin;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.atomic.AtomicBoolean;

public final class LabAtlas extends JavaPlugin {
 private final AtomicBoolean writing=new AtomicBoolean();
 private Path folder;
 private final int[] pixels=new int[80*80];
 private int cursor=0, cx=Integer.MIN_VALUE,cz=0;
 private boolean safe(){return Bukkit.getIp().equals("127.0.0.1")&&Bukkit.getOnlineMode()&&Bukkit.hasWhitelist();}
 public void onEnable(){
  if(!safe()){getLogger().severe("Not the local lab");return;}
  getDataFolder().mkdirs();folder=getDataFolder().toPath();
  Bukkit.getScheduler().runTaskTimer(this,this::scan,40,2);
 }
 private void scan(){
  if(!safe() || !Bukkit.getOnlinePlayers().isEmpty()){cursor=0;return;}
  World world=Bukkit.getWorlds().getFirst();
  // Keep the frame origin and spawn marker in the same chunk grid.
  Location sp=world.getSpawnLocation();
  int originX=(sp.getBlockX()>>4)-2,originZ=(sp.getBlockZ()>>4)-2;
  if(originX!=cx||originZ!=cz){
   cursor=0;
   cx=originX;
   cz=originZ;
  }
  int x=cx+cursor%5,z=cz+cursor/5;
  if(world.isChunkLoaded(x,z)){
   ChunkSnapshot chunk=world.getChunkAt(x,z).getChunkSnapshot(true,false,false);
   for(int i=0;i<16;i++)for(int j=0;j<16;j++){
    int y=chunk.getHighestBlockYAt(i,j);
    if(y>world.getMinHeight() && chunk.getBlockType(i,y,j).isAir())y--;
    int rgb=y<world.getMinHeight()?0:chunk.getBlockData(i,y,j).getMapColor().asRGB();
    pixels[(z-cz)*1280+j*80+(x-cx)*16+i]=rgb;
   }
  } else {
   for(int j=0;j<16;j++){
    int row=(z-cz)*1280+j*80+(x-cx)*16;
    Arrays.fill(pixels,row,row+16,0);
   }
  }
  cursor=(cursor+1)%25;
  // Publish only after all 25 chunks have been visited in one uninterrupted sweep.
  if(cursor!=0||!writing.compareAndSet(false,true))return;
  String start="{\"time\":"+System.currentTimeMillis()+",\"x\":"+cx*16+",\"z\":"+cz*16+",\"spawn\":["+sp.getBlockX()+","+sp.getBlockZ()+"],\"players\":[],\"pixels\":";
  int[] data=pixels.clone();
  Bukkit.getScheduler().runTaskAsynchronously(this,()->{
   try{
    Path tmp=folder.resolve("staging.tmp");
    Files.writeString(tmp,start+Arrays.toString(data)+"}");
    // A Windows reader can hold the destination briefly. Only the asynchronous writer waits.
    for(int retry=0;;retry++){
     try{
      Files.move(tmp,folder.resolve("atlas.json"),StandardCopyOption.REPLACE_EXISTING,StandardCopyOption.ATOMIC_MOVE);
      break;
     }catch(AccessDeniedException locked){
      if(retry>=4)throw locked;
      Thread.sleep(15L << retry);
     }
    }
   }catch(Exception ex){getLogger().warning("Map frame: "+ex.getClass().getSimpleName());}
   finally{writing.set(false);}
  });
 }
}
