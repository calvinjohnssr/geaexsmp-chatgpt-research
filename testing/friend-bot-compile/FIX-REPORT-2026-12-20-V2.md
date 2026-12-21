# Friend-Bot Build-Environment Fix Report — 2026-12-20 (v2 DRAFT, NOT PUBLISHED)

**Status of this draft:** prepared locally 2026-12-20 ~19:57 CST.
It **supersedes the clean-checkout verification boundary paragraph**
of the published `FIX-REPORT-2026-12-20.md` (inbox repo,
`testing/friend-bot-compile/`). Publication is intentionally left
to the push/publisher flow — the push agent was mid-flight on the
earlier fix report when this was written; do not publish this
draft from a second lane.

**Commit / branch:** unchanged — `f9ee8a9` on
`dev/upgrades-round1`, Calvin's fork tree
(`calvinjohnssr/geaex-friend-bot`, local push-bundle mirror).
The fixes themselves (wrapper jar committed, `gradlew` mode
100755, foojay-resolver-convention 1.0.0 in
`engine/source/settings.gradle.kts`, dual-JDK devcontainer + docs)
are exactly as the v1 fix report describes.

## What changed since v1: the verification boundary moved

Calvin changed the Muse setting the VM's egress proxy had named
(Settings → Permissions → Direct network protocols: `other_tcp`
Deny → Ask) and ordered a re-run of the clean-checkout
verification (fresh clone at `f9ee8a9`, only Temurin JDK
17.0.21.1+2 on PATH, fresh `GRADLE_USER_HOME`,
`./gradlew compileJava` in `engine/source`). Full record:
`COMPILE-REPORT-CODESPACE.md`, section "CLEAN-CHECKOUT
VERIFICATION — RE-RUN"; logs
`compile-verify-clean-checkout-rerun{,2,3}.log`.

**Now proven on this VM (new in v2):**

- The setting change took effect: during the runs a
  network-access confirmation was required and approved — under
  Deny no prompt exists, only refusal.
- The Java wrapper process **downloaded the pinned
  `gradle-9.2.1-bin.zip` from services.gradle.org, 0% → 100%** —
  the exact fetch previously refused. The old boundary ("local
  Gradle distribution download is blocked by this VM's egress
  proxy") is **closed** and this draft replaces that sentence in
  v1.
- The committed wrapper boots the pinned **Gradle 9.2.1** from a
  clean checkout ("Welcome to Gradle 9.2.1!").

**Still NOT EXECUTED on this VM (the new, precise boundary):**

- Three attempts (plain daemon run; `--no-daemon`;
  `--no-daemon` with the client JVM matched to the requested
  daemon JVM args) all stopped at the same seam: the Gradle
  daemon process starts and listens, but the **client↔daemon
  loopback connection never lands** — client errors "could not
  be connected to" / "The first result from the daemon was
  empty"; the attempt-2 daemon log shows "Daemon server
  started" with no build ever received. Exit 1 in all three
  (115 s / 25 s / 28 s).
- Consequently, on this VM: settings evaluation, foojay plugin
  resolution, JDK 21 toolchain provisioning, and the `:core` /
  `:bootstrap-geyser` / `:bootstrap-standalone` compiles remain
  **not executed locally**. They happen inside the daemon, which
  was never reached. This is an environment property of the
  VM's network controls, not a defect in the fixes or the code.
- The end-to-end compile proof remains the **Codespace run**
  (BUILD SUCCESSFUL, exit 0, 52 s, all three modules) recorded
  in `COMPILE-REPORT-CODESPACE.md`.

**Gate status:** unchanged — base-code compile gate PASSED by
demonstration (Codespace); NFA-14 (canary + Austin's decision)
still gates delivery.
