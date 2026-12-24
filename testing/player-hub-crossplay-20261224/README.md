# GEAEX · first playtest candidate
24 December 2026 · Engineering preview · No public game address

**First milestone** — one clean Java survival world, authenticated test accounts and a proven backup restore. Invite one tester only after the owner agrees. Public admission needs a separate decision. Production worlds and sign-ins stay separate.

| Component | First test | What would change the decision |
| --- | --- | --- |
| Paper survival | Stage with an allowlist and online authentication | Approve a separate host, restore a clean save and verify an invited account can rejoin |
| Windows Bedrock | Private compatibility testing | Verify signaling, gameplay, identity and reconnect from a second network |
| Live map | Private read-only preview | Approve a privacy policy and test redaction of players and claims |
| Inventory and trading | Private functional tests with game credits | Prove separate accounts, exact delivery, retry behavior and recovery, then replace the local test controls with authenticated user sessions |
| Native Bedrock worlds and add-ons | Separate track | Confirm the server inventory and compatibility for each world |
| Cash payments | Off | Separate owner and compliance review. No checkout or paid rewards in this build |

## Release checks

1. Start from fresh server data. Keep the private lab, operator tools, account fixtures, game assets and secrets out of the distribution.
2. Confirm game version and allowlist. Check restore in a second directory. Verify the snapshot contains no production data.
3. Run an invited test with a non-operator after owner approval. Confirm an uninvited account cannot enter and a normal player can reconnect after restart.
4. Observe connection quality, memory headroom and server tick times. Pause if the server exits, stops saving or cannot restore an inventory.
5. Before public access, agree capacity, moderation cover, reporting, reset policy, rollback ownership and the exact game endpoint. Do not expose the local development website.
6. If a feature fails, leave that feature off. If save integrity, account separation or access control fails, stop admissions and restore the last verified test snapshot.

[Website demonstration with sample data](https://calvinjohnssr.github.io/Geaex.github.io/). This research folder does not deploy a game server or change the website.
