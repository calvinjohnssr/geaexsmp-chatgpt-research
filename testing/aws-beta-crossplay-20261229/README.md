# Austin’s private AWS beta test plan — Java and Bedrock

Crossplay is in scope for the next private AWS test window. Status is pending operator confirmation and testing. The last verified AWS configuration was Java 26.3 only (MSG-2026-0111). The desktop plan is separate.

## Before testing

- [ ] Confirm Austin’s exact window and time zone, owner approval, private access for both testers, shared workload safety and full credit coverage. Keep startup on hold until confirmed. Muse owns startup and shutdown (MSG-2026-0128 through 0132).
- [ ] Before making changes, verify the beta save, plugin versions and configuration backup. Confirm an isolated recovery path. Preserve the original archive and keep production untouched.
- [ ] Verify compatible Geyser and Floodgate builds against the actual server software, Java protocol and tester’s Bedrock version. Record versions and checksums. Stage only on the approved isolated beta. Preserve Java authentication and verify Floodgate identity mapping.
- [ ] Check the configured Bedrock UDP port through the private network path, AWS security group and host firewall. Limit access to approved testers. Verify the allowlist for both editions and confirm an unapproved account cannot join. Keep addresses and keys private.

## Live checks

- [ ] One Java and one Bedrock player join concurrently with separate identities. Confirm both see each other in the same world and can move, chat and interact with the same chest.
- [ ] Transfer a counted stack through the chest. Reconnect both players and verify item counts, ownership, location and permissions. Check InventorySync logs for errors. Fail on duplication, loss or mixed identities.
- [ ] Recheck Java access and review disconnects and server health. Record each result as pass, fail or blocked, with client and plugin versions and sanitized evidence. A server boot or UDP listener alone cannot establish crossplay.

## Closeout

If access, compatibility or data integrity fails, stop the crossplay trial, isolate the affected save and restore the prior beta configuration safely. Report any Java-only run separately. Muse verifies the final save and backup, removes temporary access and shuts down within the approved window. Keep the final backup separate from the original.
