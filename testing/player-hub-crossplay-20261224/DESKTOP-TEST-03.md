# GEAEX SMP · Desktop Test 03

25 December 2026 UTC · Isolated two-slot Java trial · Paper 26.3 build 278 · TrialAccess and TrialAtlas 1.2.0 · Inventory Sync 1.0.0

The game relay and temporary HTTPS hub both worked after the rebuild. The open acceptance test is checkout between two independently signed-in Java players on the public trial. Only game credits are used.

## Public verification

| Test | Observed result |
| --- | --- |
| Reconnect | The Java client rejoined after startup. Local and public relay status both returned protocol 777 and one of two slots occupied. |
| Player movement | The server saved 29.61 additional blocks walked, two more jumps and 12 blocks mined during the player check. |
| Inventory | The sync service reported a birch log, leaf litter and dirt. Saved pickup counts also include an oak log. After a creeper death the storage and hotbar readback was empty. The balance remained unchanged. No restored items are assumed. |
| Terrain | All 6,400 surface cells were available, with eight colors and elevations from Y 56 to Y 89. Surface, elevation, zoom, reset and keyboard inspection worked through the public hub. The public response contained no player pins. |
| Map position | The in-game map command returned a private snapshot. A snapshot is fixed at command time. The public map does not broadcast live player positions. Trees can obscure changes underneath the canopy. |
| AtlasScout | 75 blocks of automated travel. All 30 height and color samples matched across 14 map frames. The largest comparison lag was 2.151 seconds. |
| BagRunner | Six moves and readbacks on the bot's own stacks. Both stacks returned to their original slots and both bots released their slots. |
| HTTPS | 134 checks passed with the player online. Signed-out access to the session and private dashboard returned 401 as expected. |

## Separate rehearsals

Two synthetic testers used separate browser contexts on isolated Paper with the real inventory plugin. A click move and drag back preserved quantity. Cancellation returned the item to inventory. A purchase cost 17 credits, charged a 0.85 fee and credited 16.15 to the seller. One order and one delivery were verified, with zero pending. The receipt and balances survived a browser refresh.

Additional tests covered rejection of reused login codes and invalid CSRF tokens, duplicate order handling, sign-out, a three-item whole lot, and claiming a pending delivery after clearing space in a full bag. The isolated seller rehearsal put one lime wool into escrow at 19 game credits and verified an empty seller inventory. That rehearsal created no public listing.

## How to complete public checkout

1. Two Java 26.3 players join the trial. Each runs `/testhub` and signs in privately. Use `/testhub map` to refresh a personal map snapshot.
2. Record both balances, open listings, pending deliveries and counts of one spare item. Keep personal codes and links private.
3. The seller lists one low-value item. Confirm the whole-lot price and 5% fee. The buyer buys once and checks the receipt.
4. Verify one debit, one net seller credit, one delivery, and matching inventories after reconnect. For a pending delivery, make room and claim it. Do not buy it again.

No production changes, partial production backups, private login material, personal coordinates, or account identifiers are included in this report.
