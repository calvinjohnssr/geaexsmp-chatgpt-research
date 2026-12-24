# GEAEXSMP · local Paper inventory bridge

24 December 2026 · Independent implementation for one trusted local test player.

## Result

The website redeemed a local Minecraft link code and received an inventory snapshot and server-sent updates from GeaexInventorySync 1.0.0. The browser moved five diamonds from hotbar 1 to 9. The Java client displayed the new position. Swapping hands in Minecraft moved the stack to the offhand and the browser reported slot 40. The browser returned the stack to hotbar 1. The other stack of 32 cooked beef stayed in hotbar 2. Both clients showed the starting counts and positions at the end.

This run used the actual Paper JAR and actual inventory plugin. No synthetic marketplace test is counted as a Paper purchase. The plugin reported marketplace enabled, 5% fees, 30 active listings maximum and no economy provider. Real purchases, sales, payouts, kit redemption, container transfers, Bedrock, restart recovery and multi-user isolation were not tested in this run.

## Boundaries

- Game 127.0.0.1:25585, browser http://127.0.0.1:18747/ and plugin 127.0.0.1:18748. Normal Minecraft account authentication and a local whitelist remained enabled. Only the local player was added. No production data, website sessions, credentials or server configs were imported. The plugin itself is supplied separately by its owner.
- This bridge uses a fixed local test identity. Any trusted local user with access to the browser service acts as that player. Do not publish the service, tunnel it, open firewall ports, or mount it on the public site. A production version requires actual login sessions, per-user authorization and transaction controls. The backend accepts only explicit routes, uses its own local API credential and never forwards browser-supplied account IDs.
- The lab UI permits linking and confirmed player-slot moves. It presents the market and kit views as read-only. Do not use an in-game link to a public website for this exercise. The plugin's own welcome message mentions the public site even on localhost.
- The separate fictional two-player lab on 18746 uses its own database. It does not represent these game-server results.

## Reproduce in a private working copy

1. Use Node 24, a Java 25 runtime and Paper 26.3 build 277. Obtain Paper from [PaperMC](https://papermc.io/downloads/paper) and the original inventory JAR privately from its owner. See [Paper setup](https://docs.papermc.io/paper/getting-started/) and the [Minecraft EULA](https://www.minecraft.net/en-us/eula).
2. From this folder, run `node prepare.cjs PATH_TO_PAPER_JAR PATH_TO_PLUGIN_JAR` in a fresh private workspace. It checks both digests and creates a new sibling workspace at ../../work/paper relative to this folder. It refuses to reuse an existing server. It does not accept legal terms. The person running the server must accept the EULA before setting eula=true in that local server's eula.txt. For an already prepared local installation skip this step.
3. In that paper folder run `java -XX:ActiveProcessorCount=3 -Xms512M -Xmx2G -jar paper.jar nogui`. Wait for Done. From the local console use `whitelist add YOUR_JAVA_NAME`. Leave the console running. Use `stop` in that console for a clean shutdown.
4. In this folder run `node geaex-account-routes.js`. Open http://127.0.0.1:18747/ and join 127.0.0.1:25585 through Direct Connection in Minecraft Java 26.3. Use /mclink in that world and enter the code only on localhost. If already linked, the page opens the inventory directly. Ctrl+C stops a foreground website process.
5. While connected and idle, run `node verify.cjs`. This reads the link, inventory, marketplace, kits, shulker list and event stream. It emits counts and status only. The physical client movement test is manual. Select a stack, choose Move selected stack, select an empty destination and confirm. Check the game client, swap hands there, then check the website and restore the stack. Use disposable local items.
6. Keep secrets, plugin packages, worlds, logs, screenshots, link records and player IDs out of Git. Do not commit the work directory.

## Engineering notes

The initial local join was rejected by the whitelist. A local allowlist entry resolved it without disabling authentication. One code entry failed and a fresh code succeeded. The first move attempt found a UI defect where repeated identical SSE snapshots reset the selection. The client now preserves selection for identical displayed state and cancels selection on changed state. It cannot enforce an atomic server-side revision check. Verify the destination before confirming.

The first boot logged an OSHI Windows performance-counter issue and a missing flat-world layers setting. Paper still reached Done and the flat world was playable. The fresh setup script specifies explicit flat layers for future runs. The plugin warned about missing Vault. Use a separate test economy before testing transfers of value. No production changes, deployments, admin routes or live purchases were involved.
