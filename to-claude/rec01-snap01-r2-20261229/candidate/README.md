# REC-01 / SNAP-01 corrected isolated candidate — December 29, 2026

Status: candidate correction for Muse's native rerun. Not adopted or deployed.
Evidence scope: supervised rehearsal with trusted local operators and files.

MSG-2026-0148 established that the previous candidate failed on Paper 26.3 build
277's real `System chat: Saved the game` response. It failed closed: ready true,
saved false, failed receipt. This revision corrects that matcher. No native
success is claimed for the corrected bytes; prepare, smoke, both rehearsal
boots, restore and sentinel still require Muse's rerun.

The revised synthetic suite has 86 named checks using Python subprocesses and
temporary files. Its evidence records each expected and actual outcome, the
failure reason, and the total. It does not run Java, Paper, Windows, gameplay,
the marketplace, a live Discord bot, or the final AWS backup.

## Candidate behavior and this correction

- `managed_console.py` still requires the exact readiness pattern. Only the save
  predicate has changed: after the existing bracket-prefix parsing it accepts
  `Saved the game` or one exact `System chat: ` prefix followed by that same
  complete message. Substrings, suffixes, player-chat prefixes and repeated
  wrappers are rejected. The readiness predicate is unchanged.
- The save gate reads the current child's output after draining queued lines
  and requesting `save-all flush`; it does not consult old `operator.log` text.
  A delayed response from an earlier command arriving after that drain cannot
  be distinguished from the requested save's response. This remains F1.
- Readiness, save, exit, terminate and kill waits remain independently bounded.
  Default rehearsal budgets remain 300 seconds for readiness, 30 for save, 60
  for exit, then 2 seconds per terminate/kill wait and a bounded reader join.
  Synthetic tests use shorter budgets. Their timing is not a native Windows
  guarantee or proof that descendants are killed.
- `rehearse.py` still checks both managed boots and a filesystem sentinel
  before and after archive restoration and the restore boot. The sentinel
  establishes archived-byte persistence only; it does not establish player
  inventory, balances, plugin state or copied runtime dependency identity.
- `snapshot.py` still requires a successful receipt consistent with the current
  log. It refuses stale log-only evidence. Starts and backups share one
  cooperative lock; restore does not take that lock. Snapshot publication is
  atomic and refuses to overwrite an existing archive.
- `start.py` retains the dependency and loopback checks and smoke no-player-join
  guard. Its corrected native smoke path remains unexecuted here.

## What the synthetic suite checks

The suite runs the original REC-01 contracts with both legacy console lines
and Paper's verbatim system-chat form. The two original false accepts remain
rejections: saves ignored on both boots, and save ignored only on the restored
boot. Additional assertions require a timeout specifically at save completion
with ready true, saved false and a failed receipt; the restored-boot fixture
also requires the first boot's clean receipt. A setup failure cannot satisfy
those assertions.

The positive cases record both clean boot receipts and the exact line form
actually emitted. Negative cases cover stale lines before readiness, stale
lines already queued after readiness but before the new command, old log-only
acks, and near matches from the live fixture process. They do not prove rejection
of the delayed in-flight F1 case. Thirteen raw-message cases include the actual
Paper readiness/save lines, saving-in-progress, nested prefixes and player chat.

The original SNAP-01 stale/incomplete shutdown fixtures remain rejections.
Positive backup/restore, wrong archive hash, existing target, running/stop
markers, altered logs, failed sessions, operation overlap and symlinks remain
covered. Snapshot positive tests now use the Paper system-chat fixture form.

Run from the parent package directory:

```bash
python3 tests/test_recovery_candidate.py
```

## Review findings and required operating limits

| Finding | Disposition for this candidate |
|---|---|
| F1: delayed earlier acknowledgment | Residual. Queue drain excludes already queued text only. The supervised operator must prevent competing console/save commands and record any uncertainty; it is not solved by prefix normalization. |
| F2: Paper system-chat wrapper | Save-only exact matcher corrected and covered synthetically. Native rerun remains required. |
| F3: receipt provenance | Receipts are **supervised-rehearsal consistency evidence only**. The session id is not bound to process-produced output. Anyone able to write the trial directory can forge both log and receipt. They are insufficient as unattended or independently authenticated execution evidence. |
| F4: restore outside operation lock | Unchanged. Restore only into a new, exclusively controlled destination while all writers and launchers are held. No concurrency protection is claimed for restore. |
| F5: archive hash-check/reopen race | Unchanged local-trust limit. Keep the verified archive immutable and exclusively controlled for the whole restore; no concurrent replacement or writing. |
| F6: direct-child termination only | **Native commands must invoke the actual trusted Java executable directly** with the supplied argv. No shell, batch, PowerShell, service launcher or other wrapper is supported. Process-group/descendant termination has not been implemented or tested. Python fixture executables are for synthetic tests only. |
| F7: unmanaged JVM | Cooperative locks cannot detect or stop an unrelated JVM. The operator controls below are mandatory; absence of `.running` or a lock is not proof that the directory is offline. |
| F8: unverified runtime copies | Unchanged. `versions`, `libraries`, `cache`, `plugins` and runtime files copied outside the rehearsal archive are not covered by its world/sentinel equality. For a reproducible native run, independently retain and compare an inventory of those source and copied runtime bytes. This candidate has not added that check. |

## Supervised native procedure and unmanaged-JVM control

1. Use a fresh private disposable trial under one operator's exclusive control.
   Do not reuse production, a live bot/server directory or the final backup.
2. Before either start or cold snapshot, identify processes and launch services
   that could use that trial. Record the actual Java executable, argv, PID and
   working directory where available. Confirm no other JVM uses the trial and
   no scheduled task, service or watcher can launch one during the operation.
   Hold competing launchers and writers for the entire start/save/stop/snapshot/
   restore sequence. If identity or ownership cannot be established, stop the
   test instead of inferring offline state from the lock/marker.
3. Launch the actual Java executable directly. Keep console control with the
   supervisor; do not inject other save commands. Preserve raw console lines,
   the receipt, the exact package manifest and actual process exit result.
4. After managed exit and before snapshot, confirm that the managed PID ended
   and the directory remains exclusively controlled with no unmanaged JVM or
   other writer. The program's cooperative lock does not supply that proof.
5. Keep the archive immutable through hash verification and restore. Restore
   into a new controlled directory with all launchers held, then check the
   runtime-copy inventory separately before the second direct-Java boot.

Native Paper success, Windows process behavior, real populated-world/player/
plugin recovery and an adoption decision remain outstanding. The separately
owed MSG-2026-0098 Codex return is not discharged by this candidate.

The final backup was retrieved and verified on December 27 as clarified by
MSG-2026-0145. It is not an input to this correction or the native disposable
rehearsal. Any later owner-gated handoff/restoration is separate; the AWS box
stays stopped. Production NO, $0, no test payments, and no new owner decision.
