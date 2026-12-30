# REC-01 / SNAP-01 isolated candidate — December 29, 2026

Status: prepared for independent review, not adopted or deployed.

The completed synthetic suite passed 36/36 checks using Python subprocesses and
temporary files. It did not execute Java, Paper, Windows, a real game world,
the marketplace, a live Discord bot, or the final AWS backup.

## Changes

- `managed_console.py` waits for readiness, requests `save-all flush`, observes
  a fresh exact `Saved the game` response, and only then requests `stop`.
  Readiness, save, exit, terminate and kill waits are bounded independently.
- The default rehearsal phase budgets are 300 seconds for readiness, 30 for
  save acknowledgement, 60 for exit, then 2 seconds per termination/kill wait
  and a bounded reader join. The synthetic stubborn process used shortened
  budgets and exited after 0.7112 seconds. That measurement is not a native
  Windows timing guarantee or a claim that arbitrary descendants are killed.
- `rehearse.py` checks both managed boots, copies a known filesystem sentinel
  through the archive, and checks it before and after the restore boot.
  The sentinel does not establish Minecraft inventory or balance persistence.
- `snapshot.py` requires a successful session receipt bound to the current
  operator log. It refuses stale log-only evidence. Managed starts and
  snapshots share one exclusive lock; stale locks need operator review.
  Snapshot publication is atomic and refuses to overwrite an existing archive.
- `start.py` is the proposed integration adapter. Existing dependency and
  loopback checks remain, including the original smoke no-player-join guard.
  This adapter is syntax-checked only; its native smoke path is unexecuted.
- `prepare.py`, `plan.json`, `runtime.lock.json`, `stop.py` and the rehearsal
  properties template are unchanged source inputs.

## What the executed tests establish

The six original REC-01 contracts all meet their expected outcomes, including
rejection when saves are ignored on both boots or only on the restored boot.
The extended checks reject old acknowledgements and bound a silent process.
The two SNAP-01 false-accept fixtures (old shutdown text followed by a new boot,
and an incomplete shutdown substring) are rejected. Positive backup/restore,
wrong hash, existing target, running/stop markers, altered logs, failed sessions,
operation overlap, and symlink controls also meet their expected outcomes.

Run the synthetic suite from the parent package directory:

```bash
python3 tests/test_recovery_candidate.py
```

## Required before operational acceptance

1. Independent code review and a native isolated run with the pinned Java,
   Paper and plugin versions, recording actual save text and clean exit.
2. Windows shutdown/termination behavior and launcher smoke behavior.
3. Real persisted game/player/plugin-state and marketplace recovery checks.
4. An operator-controlled rule preventing a JVM launched outside this managed
   launcher. The shared lock cannot control another program that ignores it;
   the candidate must not be represented as detecting every unmanaged process.
5. The separately authorized private transfer and verified restoration of the
   final AWS archive before the desktop can count as the recovered beta.

No secrets, game binaries, player data or private runtime logs are included.
