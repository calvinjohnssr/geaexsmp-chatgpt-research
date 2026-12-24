# Test record · 24 December 2026

**Decision** — prepare an invited Java survival rehearsal. No public admission or payments. The tests below used a private test computer, separate fresh worlds and local credits. The public demonstration continues to use sample inventory data.

## Java recovery

Paper 26.3 build 277 and Java 25 ran on loopback with authentication enabled, an empty allowlist and no gameplay plugins. RCON, query and the management server were disabled by the template.

| Run | Clean boot | Restored boot | File checks |
| --- | --- | --- | --- |
| First rehearsal | 36.161 s | 28.456 s | All 65 matched SHA-256 |
| Packaged script | 38.234 s | 27.236 s | All 65 matched SHA-256 |

Times are the server's reported startup durations, not hosting benchmarks. Both runs flushed and stopped, checked the archive, compared restored files in a separate directory and started the restored world. No player joined the recovery rehearsals. A populated-world recovery, real moderation, external connectivity and load capacity remain open.

## Private crossplay

- The lab used Paper 26.3 build 277, Geyser 2.12.2 build 1352, Floodgate 2.2.5 build 143, GeaexInventorySync 1.0.0, VaultUnlocked 2.21.1 and EssentialsX 2.22.1. The client was Minecraft for Windows. The Java and Bedrock profiles had separate identities. The lab registered the test buyer directly with the plugin after an authenticated join. This was not a public website sign-in test.
- Geyser returned HTTP 200 on the documented metadata route. A Bedrock client reached Paper and was first denied by the allowlist. After an identity-specific approval, the same client joined, the sync plugin showed it online and the buyer had 200 test credits. No new subscription was purchased.
- An empty delivery claim returned success. Credits, inventory, pending count and history stayed unchanged. The buyer went offline with its link and balance intact. The bridge logged a timeout at disconnect.
- An earlier Java-only test with a different local world verified whole-stack click moves, pointer dragging, offhand sync, listing cancellation and a paid test sale with a 5% fee. The offline test buyer’s queue is separate. It cannot prove Bedrock delivery.

## Map checks

The private map collects an 80 × 80 view from loaded Paper chunks, emits edition labels without account IDs, and expires stale frames after 12 seconds. The flat world produced 6,400 colored cells, a single grass color and a Bedrock marker in successive fresh frames. The server had no terrain loaded before a player arrived. The browser was not authorized for a visual check of this new map. Fourteen Node assertions passed against the coordinate and frame validation functions.

The separate source-only terrain sampler in this folder intentionally publishes no player positions. On a restored survival copy, the first read captured 256 cells and logged a transient Windows file-lock warning. A revised asynchronous write retries brief sharing conflicts. A second run temporarily loaded 25 chunks in a disposable world, recorded all 6,400 cells with seven colors, removed the load requests, saved and stopped. That run logged no recurrence. No load requests were added to the active crossplay server. A retry-enabled private build is staged for the next restart. The running private server still uses the previous writer.

## Marketplace delivery

We used the real inventory plugin API on the private crossplay server with a Java player and a separate authenticated Windows Bedrock buyer. Only one game client ran at a time. The new browser tab and direct control of Minecraft for Windows were unavailable, so the human joined each game. The trade ran through the plugin interface. The new website's click and drag interactions still need a browser retest on this build.

| Step | What the server recorded |
| --- | --- |
| Authenticate | Bedrock and Java took turns joining the same test world. Map data changed to the connected edition. |
| Move and list | The Java test stack of three emeralds moved from hotbar 1 to 9 and back. One emerald went into a 100-credit auction. Two remained with Java. |
| Purchase | The offline Bedrock balance went from 200 to 100. Java went from 0 to 95. The paid history recorded a 5-credit fee. The auction disappeared. |
| Duplicate request | The same request identifier returned success again. Comparing before and after showed one order, one history entry per side, one pending item and no further change to credits or inventory. |
| Reconciliation | Both histories referenced the same transaction as the delivery record. The pending item plus the two Java items accounted for the three starting emeralds. |
| Bedrock reconnect | Delivery completed automatically. The sync snapshot and a separate Paper entity inventory check both showed one emerald in the first hotbar slot. The two Java emeralds stayed with the seller. |
| Final receipt | The same transaction advanced from PAID to COMPLETED. One delivery record changed from PENDING to DELIVERED with zero remaining. A later claim delivered zero items and left inventory and balances unchanged. The world saved successfully. |

Run `node receipt-test.cjs` for the two synthetic examples and seven negative cases. The same checks were applied to the private queued and delivered receipts. No real money was used.

## Remaining limits

- Both games together and two local server processes exhausted Windows memory during an earlier launch. A smaller Java heap and one active game client at a time allowed testing to continue. Do not size a public host using these measurements.
- There were Windows performance-counter warnings and startup profiler timeouts. No OS counter or network settings were changed. The source server also reported an available Paper build update. Recheck compatibility on a fresh copy before exposure.
- The lab map is an independent sampler. It has no production map connection, claims trading, rent changes, admin controls or teleports. Verify the owner’s map plugin and data contract separately before replacing any existing feature.
- Require a separate approved host, a real session and authorization model, an off-machine backup and rollback drill, a tested moderation workflow and external connection tests before public admission. Keep real-money features disabled.
