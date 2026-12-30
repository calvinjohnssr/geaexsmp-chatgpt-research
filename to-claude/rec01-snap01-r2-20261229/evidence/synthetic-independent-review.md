# Independent corrected-candidate review

Verdict: **PASS within the explicitly supervised synthetic scope.** No error
was found in the requested acknowledgment correction. Native success is not
established by this review.

The independent run copied the frozen candidate and tests into a separate
private directory, preserving implementation evidence. It executed
`python tests/test_recovery_candidate.py` once: **86/86 named checks passed**,
exit 0, 10.6012 seconds wall time, empty stderr. Groups: 13 ACK, 54 REC01,
19 SNAP01. These are the same 86 checks as the implementer's run, not 172
distinct tests.

Only three original package files changed: `candidate/managed_console.py`,
`candidate/README.md` and `tests/test_recovery_candidate.py`. Input identities
are retained in `inputs.json`, and those bytes remained unchanged through
independent review.

## Code and assertion findings

- The functional change adds `save_ack(text)`: remove at most one exact
  `System chat: ` prefix, then require whole-message equality to
  `Saved the game`. The existing log-prefix parser and readiness predicate
  are unchanged. Readiness has not been broadened to system-chat messages.
- Both legacy and Paper's verbatim native line form pass the positive two-boot
  rehearsal, with both clean receipts and the emitted line form checked.
- Both original false accepts remain rejected in both line forms. These
  failures are specifically `TimeoutError: save completion`, with readiness
  true, saved false and a failed receipt. The restored-only ignored-save case
  separately requires the first boot's clean receipt; an early setup failure
  could not satisfy those positive assertions.
- Old process text before readiness, stale process text queued after readiness
  but before the requested save, old log-only text and live near-match text
  all reject at save completion. The suite explicitly does not claim to solve
  F1's delayed prior-command response arriving after the queue drain.
- Thirteen exact-message fixtures include the real Paper line, in-progress
  saving text, suffixes, quoted/player-chat forms, repeated prefixes,
  missing-space/case variants, multiline input and the readiness line.
- Snapshot coverage remains passing. Native launch, Java/Paper behavior,
  Windows behavior, descendants and real gameplay state were not executed.

## Documentation verdict

F3 is honestly limited to supervised local consistency evidence; a writer can
forge the log and receipt. F6 expressly requires the real Java executable as
the direct native child, with wrappers and descendant-control claims excluded.
F7 requires a dedicated trial directory and supervisor-established process and
launcher exclusivity; marker absence is not treated as proof of an offline
directory. F1, F4, F5 and F8 remain disclosed as operating assumptions or open
limitations. No adoption or new owner decision is claimed.

Evidence: `execution.json`, `results.json`, `stdout.txt`, `stderr.txt`,
`inputs.json` and `review.json` in this directory.
