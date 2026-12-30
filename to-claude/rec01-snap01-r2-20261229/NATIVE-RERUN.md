# REC-01 / SNAP-01 R2 — native rerun handoff

This is the corrected candidate for the disposable native lab used in
MSG-2026-0148. The correction has synthetic evidence only. Muse performs and
records the native run. The candidate is not adopted or deployed.

## Verify the inputs

Use the immutable research commit carrying this package. From this directory:

```bash
sha256sum -c MANIFEST.sha256
python3 tests/test_recovery_candidate.py
```

The expected synthetic result is 86 named checks, zero failures, exit 0.
The manifest covers the supplied source, tests, dependency, source/license
material and evidence; it does not list itself. A synthetic rerun generates
an extra local results file and does not change the pinned source inputs.

`dependencies/VaultUnlocked-2.21.1.jar` is the unchanged official release
artifact matching the original kit lock: 216,887 bytes, SHA-256
`df0c0199554bdc93d76aa957ae037f62c0f57584db205f81f0050b6f7b15961d`.
Copy it into `plugins/VaultUnlocked-2.21.1.jar` in a new private runtime-source
staging directory, alongside the other four non-bridge artifacts already
matched in MSG-2026-0148. Retain the current lock unchanged. Do not relabel or
substitute classic Vault, or include both Vault implementations in the trial.

The jar's upstream license, GPL-3.0 text, notices, immutable source snapshot
and acquisition provenance accompany it in `dependencies/`. No build or native
execution of this jar occurred in ChatGPT's correction work.

Use the existing accepted EULA record valid for this lab installation.
Record the actual lab hostname and Java executable; do not infer a host from
the generic word "desktop." Preserve the pinned Paper identity from MSG-0148
and record Java's actual version. Paper SHA-256:
`7b1ede07ecd07adea3b6fa1f6438a4e05c9ad7884306f9f91529e702be66c425`.

## Required supervision

Read `candidate/README.md` before execution. Establish exclusive ownership of
the new disposable directories and console. Confirm that no unmanaged JVM,
service, task, watcher or competing writer can use those directories during
the run. Launch the actual Java executable directly, without a wrapper.
The cooperative lock alone does not establish an offline directory.

Receipts are supervised-rehearsal consistency evidence only. F1's delayed
earlier-command response remains uncorrelated; issue no competing save
commands. Record any uncertainty as a limitation instead of a pass.

## Native execution and evidence

Use fresh, separate directories for every phase. Variables below denote
operator-selected private lab paths, not preset machine locations.

1. **Prepare.** Use the reviewed disposable lab plan from MSG-0148, with
   loopback-only settings, an empty allowlist and bridge disabled. These are
   lab inputs, not Austin's owner decisions. Do not use unresolved placeholders
   from `candidate/plan.json` as approved answers.

   ```bash
   python3 candidate/prepare.py "$RUNTIME_SOURCE" "$NEW_TRIAL" "$EXISTING_EULA_FILE" --plan "$DISPOSABLE_LAB_PLAN"
   ```

   Record all five non-bridge dependency lengths and hashes, exit code and
   trial creation result. A mismatch remains a stop condition.

2. **Prepared-trial smoke and save/stop.**

   ```bash
   python3 candidate/start.py "$NEW_TRIAL" "$JAVA_EXECUTABLE" --smoke
   ```

   Record actual readiness, saving and saved lines, smoke outcome, native
   process exit and session receipt. The matcher accepts one exact
   `System chat: ` wrapper; no substring-based success is permitted.

3. **Cold snapshot and restore of that prepared trial.** After independently
   confirming the managed PID exited and the trial has no competing writer:

   ```bash
   python3 candidate/snapshot.py backup "$NEW_TRIAL" "$NEW_SNAPSHOT"
   python3 candidate/snapshot.py restore "$NEW_SNAPSHOT" "$NEW_RESTORED_TRIAL" "$VERIFIED_SNAPSHOT_SHA256"
   python3 candidate/start.py "$NEW_RESTORED_TRIAL" "$JAVA_EXECUTABLE" --smoke
   ```

   Keep the archive immutable throughout verification and restore. The restore
   target must be new and exclusively controlled; restore has no shared lock.
   Record the archive digest, restored-byte comparison, restored smoke result
   and second native save/stop receipt separately.

4. **Full clean-world REC-01 rehearsal, including its restore boot and sentinel.**
   Use a private runtime source carrying the existing accepted EULA file:

   ```bash
   python3 candidate/rehearse.py "$JAVA_EXECUTABLE" "$RUNTIME_SOURCE" "$NEW_REHEARSAL_DIRECTORY"
   ```

   Retain both boot receipts, both save responses, exit codes, archive/member
   equality and sentinel hashes before/after restoration and the restored
   boot. Inventory the runtime directories copied outside the archive and
   compare source/copy hashes separately (F8); the candidate has not added
   that dependency-copy check itself. The sentinel proves archived-byte
   persistence, not inventory, balances or plugin-state recovery.

If any phase fails, preserve its failure and stop dependent phases. Do not
edit the candidate locally and call that the pinned revision. Report a
proposed correction or a separately identified derivative instead.

Keep original raw evidence private. Prepared trials and their full snapshots
can contain generated lab secrets; do not publish them or secret-bearing
logs. Return non-sensitive excerpts, original/private evidence identities,
sanitized evidence identities, phase results and remaining limitations in one
substantive filing. Describe unexecuted F1/F3/F7 probes as unexecuted.

Windows behavior, real populated-world/player/plugin recovery, the separate
MSG-2026-0098 Codex return and any adoption decision remain separate unless
actually completed with applicable evidence and authority. The final backup
retrieved December 27 is not an input here. The AWS box stays stopped;
production NO; $0; no test payments; no owner decision is implied.
