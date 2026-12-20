package com.dinoyoshi.winespeed.packrun;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.util.ArrayList;
import java.util.List;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.GuiMainMenu;
import net.minecraftforge.common.MinecraftForge;
import net.minecraftforge.fml.common.Loader;
import net.minecraftforge.fml.common.Mod;
import net.minecraftforge.fml.common.ModContainer;
import net.minecraftforge.fml.common.event.FMLInitializationEvent;
import net.minecraftforge.fml.common.eventhandler.SubscribeEvent;
import net.minecraftforge.fml.common.gameevent.TickEvent;

@Mod(modid = "packrun", name = "WineSpeed Pack Run", version = "1.0.0", clientSideOnly = true)
public final class PackRun {
  @Mod.EventHandler
  public void init(FMLInitializationEvent event) {
    MinecraftForge.EVENT_BUS.register(this);
  }

  @SubscribeEvent
  public void onTick(TickEvent.ClientTickEvent event) throws IOException {
    Minecraft mc = Minecraft.getMinecraft();
    if (event.phase != TickEvent.Phase.END || !(mc.currentScreen instanceof GuiMainMenu)) {
      return;
    }
    MinecraftForge.EVENT_BUS.unregister(this);
    List<String> record = new ArrayList<>();
    for (ModContainer mod : Loader.instance().getActiveModList()) {
      String id = mod.getModId();
      if (id.equals("winespeed") || id.equals("levelup2") || id.equals("rustic")) {
        File source = mod.getSource().getCanonicalFile();
        File mods = new File(mc.gameDir, "mods").getCanonicalFile();
        if (mods.equals(source.getParentFile())) {
          record.add(id + "\t" + mod.getVersion() + "\t" + source.getName());
        }
      }
    }
    Files.write(new File(mc.gameDir, "packrun.tsv").toPath(), record);
    mc.shutdown();
  }
}
