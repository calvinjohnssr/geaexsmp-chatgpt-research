import org.bukkit.Bukkit;
import org.bukkit.plugin.java.JavaPlugin;
import com.earth2me.essentials.Essentials;
import com.earth2me.essentials.User;
import com.earth2me.essentials.api.Economy;
import net.geaexsmp.inventorysync.InventorySyncPlugin;
import java.math.BigDecimal;
public final class LabBuyer extends JavaPlugin {
 public void onEnable(){
  if(!"127.0.0.1".equals(Bukkit.getIp()) || Bukkit.getPort()!=25585 || !Bukkit.getOnlineMode() || !Bukkit.hasWhitelist()){
   getLogger().severe("Lab boundary check failed");return;
  }
  Bukkit.getScheduler().runTaskLater(this,this::setup,80L);
 }
 private void setup(){
  try{
   var plugin=(InventorySyncPlugin)Bukkit.getPluginManager().getPlugin("GeaexInventorySync");
   var ess=(Essentials)Bukkit.getPluginManager().getPlugin("Essentials");
   String name="LabBuyer883";
   if(plugin.getLinkStore().getByUserId("labnpc01")!=null){getLogger().info("Existing buyer retained");return;}
   if(!Economy.playerExists(name)) Economy.createNPC(name);
   if(!Economy.isNPC(name))throw new IllegalStateException("Only a local NPC may be used");
   User npc=ess.getUser(name);
   if(npc==null)throw new IllegalStateException("No NPC");
   npc.setMoney(new BigDecimal("500.00"));
   var result=plugin.getLinkStore().link("labnpc01",npc.getUUID().toString(),name);
   getLogger().info("Lab NPC registered: "+result+" balance "+npc.getMoney());
  }catch(Exception e){getLogger().severe("NPC unavailable: "+e.getClass().getSimpleName()+" "+e.getMessage());}
 }
}
