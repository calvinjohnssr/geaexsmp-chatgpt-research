# GEAEXSMP · local Paper inventory bridge

24 December 2026 · Independent implementation for one trusted local test player.

## Economy and inventory retest · 24 December 2026

The following run supersedes the earlier no-economy baseline. All currency is local game currency. One authenticated Minecraft Java player sold to a local EssentialsX NPC. Both accounts used the real inventory plugin and Vault economy.

| Test | Observed result |
| --- | --- |
| Setup | Paper 26.3 build 277, GeaexInventorySync 1.0.0, VaultUnlocked 2.21.1 and EssentialsX 2.22.1. The plugin detected the economy and 5% fee. |
| Inventory | Five diamonds in hotbar 1, twelve disposable emeralds in hotbar 2 and 32 cooked beef in storage slot 10. Two clicks moved the emeralds to hotbar 9. |
| Drag | Initial HTML drag failed in the embedded browser. Pointer capture fixed it. Dragging from 9 to 2 returned all twelve. |
| List and reject | One emerald for 100 over 12 hours. Stack fell to 11. Seller purchase returned HTTP 403. No money moved. |
| Cancel and claim | Cancellation restored all 12, marked the return DELIVERED and closed the listing. Claiming an empty queue left 12. |
| Website purchase | Relisted one for 100. The browser's test buyer button completed the payment. Minecraft displayed a marketplace message. Seller 0 → 95, buyer 500 → 400. Fee 5. |
| Reconciliation | Both histories contain one matching PAID transaction. The return and sale appear as CANCELLED and SOLD. No active listing remains. |
| Already sold | A fresh purchase request for the closed listing returned HTTP 409. The ledger still shows a single payment. Same-request replay and concurrent races remain untested. |
| Final artwork pass | Two clicks moved 11 emeralds from slot 2 to 9. Drag returned 11 to slot 2. Both positions appeared in Minecraft. The other stacks retained their counts. The receipt shows the fee, net and pending delivery. |
| Automated verification | Linked, online, 3 occupied slots, economy available, 0 active auctions, 0 shops, 2 seller listing records, 1 sale, 1 seller return, 1 kit, 0 boxes. Summary and shop endpoints responded. Event stream matched the snapshot. |

**Delivery limit** The offline buyer has one pending emerald. No second authenticated player collected it. A paid sale and successful physical delivery are distinct states. Before release, test claiming on a second client with space, full inventory, reconnection and restart recovery. Test concurrent purchases and inventory revisions before allowing real player balances.

## Local reproduction

1. Follow the Paper setup below. With Paper stopped, install [VaultUnlocked](https://modrinth.com/plugin/vaultunlocked/version/PekMzpZA) and [EssentialsX core](https://modrinth.com/plugin/essentialsx/version/B0EYVC8h) in the private lab plugins directory. Check the vendor hashes. This run checked both SHA-512 digests.
2. Run `node build-buyer.cjs` in this folder with JDK 25 on PATH after Paper has populated its libraries. The helper builds a lab-only plugin using LabBuyer.java and plugin.yml. Start Paper. The fixture requires loopback, online mode, the lab port and a whitelist. It links a local NPC with 500 units once. Do not install this fixture or expose this website outside the lab.
3. Join locally and give the single player 12 emeralds from the local console. Use an empty hotbar destination. Click the source and destination, then drag back. Check the Minecraft hotbar after each move.
4. In Sell, select the emerald stack, quantity 1 and total price 100. Create a 12-hour listing. Cancel in Auction House and check Deliveries. Repeat the listing and use Buy as test NPC. Inspect Sales & Purchases. Run `node verify.cjs` and `node economy-check.cjs --sold` to verify the precise single-sale baseline. Omit --sold for a general read-only status check. Do not repeat paid actions against an existing baseline.
5. The menu reproduces the public navigation groups and seven marketplace tabs. Public destinations are disabled. This is a partial player hub, with read-only shop and kit views. The three displayed item icons use the same [website image source](https://github.com/PrismarineJS/minecraft-assets/tree/master/data/1.21.8/items). Place locally permitted diamond.png, cooked_beef.png and emerald.png in ../../work/site-art. The repository uses initials when local files are absent. No artwork, plugin JARs, keys, world files, user IDs or raw logs are included.

## Initial inventory run before economy installation

The website redeemed a local Minecraft link code and received an inventory snapshot and server-sent updates from GeaexInventorySync 1.0.0. The browser moved five diamonds from hotbar 1 to 9. The Java client displayed the new position. Swapping hands in Minecraft moved the stack to the offhand and the browser reported slot 40. The browser returned the stack to hotbar 1. The other stack of 32 cooked beef stayed in hotbar 2. Both clients showed the starting counts and positions at the end.

This run used the actual Paper JAR and actual inventory plugin. No synthetic marketplace test is counted as a Paper purchase. The plugin reported marketplace enabled, 5% fees, 30 active listings maximum and no economy provider. Real purchases, sales, payouts, kit redemption, container transfers, Bedrock, restart recovery and multi-user isolation were not tested in this run.

## Boundaries

- Game 127.0.0.1:25585, browser http://127.0.0.1:18747/ and plugin 127.0.0.1:18748. Normal Minecraft account authentication and a local whitelist remained enabled. Only the local player was added. No production data, website sessions, credentials or server configs were imported. The plugin itself is supplied separately by its owner.
- This bridge uses a fixed local test identity. Any trusted local user with access to the browser service acts as that player. Do not publish the service, tunnel it, open firewall ports, or mount it on the public site. A production version requires actual login sessions, per-user authorization and transaction controls. The backend accepts only explicit routes, uses its own local API credential and never forwards browser-supplied account IDs.
- The lab UI permits direct player-slot moves, listing, cancellation, claims and test purchases. Do not use an in-game link to a public website for this exercise. The plugin's own welcome message mentions the public site even on localhost.
- The separate fictional two-player lab on 18746 uses its own database. It does not represent these game-server results.

## Reproduce in a private working copy

1. Use Node 24, a Java 25 runtime and Paper 26.3 build 277. Obtain Paper from [PaperMC](https://papermc.io/downloads/paper) and the original inventory JAR privately from its owner. See [Paper setup](https://docs.papermc.io/paper/getting-started/) and the [Minecraft EULA](https://www.minecraft.net/en-us/eula).
2. From this folder, run `node prepare.cjs PATH_TO_PAPER_JAR PATH_TO_PLUGIN_JAR` in a fresh private workspace. It checks both digests and creates a new sibling workspace at ../../work/paper relative to this folder. It refuses to reuse an existing server. It does not accept legal terms. The person running the server must accept the EULA before setting eula=true in that local server's eula.txt. For an already prepared local installation skip this step.
3. In that paper folder run `java -XX:ActiveProcessorCount=3 -Xms512M -Xmx2G -jar paper.jar nogui`. Wait for Done. From the local console use `whitelist add YOUR_JAVA_NAME`. Leave the console running. Use `stop` in that console for a clean shutdown.
4. In this folder run `node geaex-account-routes.js`. Open http://127.0.0.1:18747/ and join 127.0.0.1:25585 through Direct Connection in Minecraft Java 26.3. Use /mclink in that world and enter the code only on localhost. If already linked, the page opens the inventory directly. Ctrl+C stops a foreground website process.
5. While connected and idle, run `node verify.cjs`. This reads the link, inventory, marketplace, kits, shulker list and event stream. It emits counts and status only. The physical client movement test is manual. Click a stack and then an empty destination or drag between slots. Check the game client, swap hands there, then check the website and restore the stack. Use disposable local items.
6. Keep secrets, plugin packages, worlds, logs, screenshots, link records and player IDs out of Git. Do not commit the work directory.

## Engineering notes

The initial local join was rejected by the whitelist. A local allowlist entry resolved it without disabling authentication. One code entry failed and a fresh code succeeded. The first move attempt found a UI defect where repeated identical SSE snapshots reset the selection. The client now preserves selection for identical displayed state and cancels selection on changed state. It cannot enforce an atomic server-side revision check. Verify the destination before dropping.

The first boot logged an OSHI Windows performance-counter issue and a missing flat-world layers setting. Paper still reached Done and the flat world was playable. The fresh setup script specifies explicit flat layers for future runs. The plugin warned about missing Vault. The economy retest above addressed that warning. No production changes, deployments, admin routes or live purchases were involved.
