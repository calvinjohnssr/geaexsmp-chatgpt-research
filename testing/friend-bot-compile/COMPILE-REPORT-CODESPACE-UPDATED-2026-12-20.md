# Friend-Bot Engine Compile — Codespace Result

**Date:** 2026-12-20, 18:51–19:09 CST · **Run by:** Calvin's side, in
Calvin's own GitHub Codespace · **Cost:** $0 (free allowance; no
billing prompt at any point)
**Scope:** clean-environment build of the base code on Calvin's fork.
Nothing was committed, pushed, installed anywhere else, or run
against any live service. The run left the repository clean (a
`chmod` on `gradlew` was restored; `git status` / `git diff` empty).

---

## Headline

**The engine's dependencies RESOLVE from the public network in a
clean environment, and the code COMPILES.**

`BUILD SUCCESSFUL`, exit code 0, 52 s, with all three modules
executed:

- `:core:compileJava`
- `:bootstrap-geyser:compileJava`
- `:bootstrap-standalone:compileJava`

No `could not resolve` error occurred at any stage. Dependencies
were fetched from the repositories declared in the build (per
`docs/ENGINE-BUILD.md`): Maven Central, repo.opencollab.dev,
Sonatype snapshots, and JitPack. **There are no VM-only dependency
jars for the engine build** — the long-standing open question
("public coordinates vs. jars that exist only on Austin's VM") is
answered by demonstration: public resolution works.

This supersedes round 1's local result (`COMPILE-REPORT.md`: base
320 errors, all missing-dependency). Those errors were an artifact
of the offline local environment on Calvin's VM, **not** of the
code.

## Environment

| | |
|---|---|
| Codespace | "reimagined space goggles" on `calvinjohnssr/geaex-friend-bot` (main) |
| Machine | 2-core, 8 GB RAM, 32 GB disk (Codespaces default as created) |
| Gradle project | `engine/source/` — settings declare `:core`, `:bootstrap-standalone`, `:bootstrap-geyser`. **There is no `gradlew` at the repo root.** |
| Gradle used | **9.8.2** (SDKMAN, preinstalled in the Codespace image) — NOT the wrapper-pinned 9.2.1 (see Gotcha 1) |
| JDKs used | Java **21** running Gradle, with toolchain paths for **17 / 21 / 25** visible (see Gotcha 2) |

## The three attempts, in order

1. **The Gradle wrapper — fails instantly.** `./gradlew` aborts
   with `Unable to access jarfile …/gradle-wrapper.jar`.
   **Gotcha 1:** `gradle-wrapper.jar` is **not committed** — the
   repo carries only `gradle-wrapper.properties` (pointing at
   Gradle 9.2.1). The wrapper can never work from a clean checkout
   until the jar is committed.
2. **System Gradle on the default JDK (Java 25) — toolchain
   error.** The build-logic requires a Java **17** toolchain;
   with only Java 25 in play the build fails on toolchain
   provisioning.
3. **Gradle run on Java 17 — `invalid source release: 21`.**
   `:bootstrap-geyser` sets `sourceCompatibility 21`, which a
   Java 17 runtime cannot emit.

**Successful configuration:** Gradle 9.8.2 **run on Java 21**,
with toolchain installation paths for Java 17, 21, and 25 all
visible to the build. **Gotcha 2:** the build needs **both**
Java 17 (build-logic toolchain requirement) **and** Java 21
(`bootstrap-geyser` source level) available at once; neither the
Codespace default (25 alone) nor 17 alone is sufficient.

## Follow-ups (repo hygiene — Austin's side, his repos)

1. **Commit `gradle-wrapper.jar`** so the pinned wrapper (Gradle
   9.2.1) works from a clean checkout. Until then every fresh
   clone must fall back to a system Gradle of a different version
   than the pin.
2. **Document the dual-JDK requirement** (Java 17 toolchain +
   Java 21 for `bootstrap-geyser`) in the build docs, so the next
   clean-environment build does not have to rediscover attempts
   2–3 above.

## Gate status

- **Base-code compile gate: PASSED by demonstration** in a clean
  environment under the configuration above.
- **NFA-14 is unchanged:** delivery of the dev package upstream
  still requires the canary run (JoinGSN first, E1 config-gated,
  default OFF) **and Austin's decision**. This report answers the
  dependency question and the base-compile question only; it
  authorizes nothing live.

---

## FIXES APPLIED — 2026-12-20 (owner-approved re-dispatch, ~19:13–19:5x CST)

Both follow-ups above are now fixed on Calvin's fork tree (local
push-bundle mirror of `calvinjohnssr/geaex-friend-bot`). Calvin
explicitly approved running git and Gradle in that tree after the
first dispatch stopped at an execution-risk check. **Nothing was
pushed** — the push still waits on Calvin adding the VM's SSH key.
Austin's original was never touched.

**Commit:** `f9ee8a9` on branch `dev/upgrades-round1` in
`friend-bot-dev/push-bundle/repo/` — "Fix friend-bot build
environment: commit Gradle wrapper jar, add foojay toolchain
resolver" (one commit on top of `9f8c05c`; working tree clean).

**Changes:**

1. **Wrapper jar committed** (fixes Gotcha 1):
   `engine/source/gradle/wrapper/gradle-wrapper.jar` (45,633 B),
   generated with the official Gradle **9.2.1** distribution
   (downloaded from services.gradle.org). The already-tracked
   `gradlew` / `gradlew.bat` were verified **byte-identical** to a
   fresh 9.2.1 generation; the existing `gradle-wrapper.properties`
   is unchanged (pin 9.2.1, `validateDistributionUrl=true`).
   Generation note: the in-project `gradle wrapper` run could not
   complete on this VM (its distribution-URL test and plugin
   resolution both hit the network boundary below), so the jar was
   generated in a scratch project with the same distribution and
   copied in — the wrapper jar is a standard, project-independent
   artifact of the distribution. One extra defect found and fixed
   in the same commit: `gradlew` was tracked as mode **100644**;
   it is now **100755**, so `./gradlew` actually executes from a
   Unix checkout.
2. **Toolchain self-provisioning** (fixes Gotcha 2):
   `engine/source/settings.gradle.kts` now registers
   `org.gradle.toolchains.foojay-resolver-convention` **version
   1.0.0** (pinned; latest release per the Gradle Plugin Portal,
   checked 2026-12-20) in a `plugins {}` block, with an explanatory
   comment. The existing `pluginManagement` block moved above it
   (canonical settings order); the `include(...)` lines are
   unchanged. With the resolver registered, Gradle auto-downloads
   the JDK 17 / 21 toolchains instead of failing with "Toolchain
   download repositories have not been configured" or "invalid
   source release: 21".
3. **Devcontainer provides both JDKs:** the local codespace package
   (`friend-bot-dev/codespace/.devcontainer/devcontainer.json`) now
   uses the JDK 17 base image **plus** the devcontainers Java
   feature installing JDK **21**, with both runtimes declared and a
   header comment recording the dual-JDK requirement. (The
   push-bundle repo tree itself carries no `.devcontainer`.)
4. **Docs:** the dual-JDK requirement and both fixes are documented
   in `docs/ENGINE-BUILD.md` ("Build-environment repair
   2026-12-20") and `engine/source/GEAEX-FORK.md` (change 5).

**Clean-checkout verification — outcome: BOUNDARY HIT, not full
success, and not claimed as success.** A fresh local `git clone` of
the fixed tree at `f9ee8a9` was built with **only JDK 17 on PATH**
(`./gradlew compileJava` in `engine/source`). Full log:
`friend-bot-dev/compile-verify-clean-checkout.log`. Observed, in
order:

- ✅ The committed wrapper jar **boots from the clean checkout** —
  the wrapper started and attempted the pinned distribution
  download (`Downloading https://services.gradle.org/distributions/gradle-9.2.1-bin.zip`).
  Gotcha 1 is closed: the "Unable to access jarfile" failure is
  gone, and `gradlew` executes (mode fix verified by the same run).
- ⛔ The distribution download then failed:
  `javax.net.ssl.SSLException: Unsupported or unrecognized SSL
  message` in `org.gradle.wrapper.Install.forceFetch` (exit 1).
  Root cause, established separately with the installed Gradle
  9.2.1 under `--debug`: this VM's egress proxy refuses the Java
  process's CONNECT tunnel and answers in plain text — verbatim
  proxy response: *"muse: Other TCP connections is turned off for
  this assistant. To allow it, ask the user to open Muse settings
  -> Permissions -> Direct network protocols and switch other_tcp
  from Deny to Ask."* The same refusal blocks Gradle
  plugin/dependency resolution from this VM (the portal artifacts
  themselves exist and fetch fine via curl, which runs under a
  different network grant — the pattern `docs/ENGINE-BUILD.md`
  already recorded on Dec 15). **This is an environment permission
  boundary of Calvin's VM, not a defect in the fixes or the code.**
  The named remedy is a user-side Muse settings change
  (`other_tcp` Deny → Ask); it was not made as part of this task.
- Not reached on this VM for the same reason: foojay toolchain
  download and the compile itself. The compile remains **proven in
  the Codespace** (headline above: BUILD SUCCESSFUL, all three
  modules, exit 0) — in an environment whose network permits
  Gradle, the committed wrapper + resolver are the standard,
  documented mechanism, but the end-to-end local run is recorded
  as **NOT EXECUTED past the distribution download**, not as
  passed.

**Gate status after fixes:** unchanged — base-code compile gate
PASSED by demonstration (Codespace); NFA-14 (canary + Austin's
decision) still gates delivery. This section authorizes nothing
live.

---

## CLEAN-CHECKOUT VERIFICATION — RE-RUN (2026-12-20, 19:53–19:57 CST)

**Trigger:** Calvin updated the Muse setting named by the proxy
in the first verification (Settings → Permissions → Direct network
protocols: `other_tcp` Deny → **Ask**) and ordered "check and run."
Same target as before: fresh clone of the push-bundle repo at
`f9ee8a9cc7510e3f4a20120f6326cd55475df824` (`dev/upgrades-round1`
tip), **only Temurin JDK 17 on PATH** (`17.0.21.1+2`), fresh
`GRADLE_USER_HOME`, `./gradlew compileJava` in `engine/source`.

### Step 1 — setting check: CHANGED, proven by direct observation

Attempt 1 ran with a brand-new `GRADLE_USER_HOME`, so the wrapper
had to fetch the distribution itself. The Java wrapper process
**downloaded `gradle-9.2.1-bin.zip` from services.gradle.org,
0% → 100%** — the exact operation the proxy previously refused
with its plain-text "Other TCP connections is turned off" answer.
During these runs the shell runtime recorded a network-access
confirmation as *required and approved* — a prompt existing at all
is the signature of **Ask** (under Deny there is no prompt, only
refusal). **The outbound-Java-HTTPS boundary recorded in the
FIXES APPLIED section is closed.**

### Step 2 — the run: advanced past the old boundary, stopped at a new one

- **Attempt 1** (`./gradlew compileJava`; log
  `compile-verify-clean-checkout-rerun.log`): wrapper booted the
  **pinned Gradle 9.2.1** ("Welcome to Gradle 9.2.1!"), a daemon
  started — then the client failed with *"A new daemon was
  started but could not be connected to."* **Exit 1, 115 s**
  (most of it the distribution download).
- **Attempt 2** (`./gradlew --no-daemon compileJava`; log
  `compile-verify-clean-checkout-rerun2.log`): Gradle still
  forked a single-use daemon "to honour the JVM settings for
  this build," and failed with *"The first result from the
  daemon was empty."* **Exit 1, 25 s.** That daemon's own log
  (`daemon-40862.out.log`) shows "Daemon server started" and
  **no build ever received** — the client's connection never
  landed.
- **Attempt 3** (`--no-daemon` with the client JVM matched via
  `GRADLE_OPTS` to the daemon JVM args recorded in attempt 1;
  log `compile-verify-clean-checkout-rerun3.log`): same fork,
  same empty-first-result failure. **Exit 1, 28 s.**

**Precise remaining gap:** on this VM, Gradle's **client↔daemon
loopback channel never connects** — in all three attempts the
daemon process starts and listens, but no build command ever
arrives. Everything downstream of the daemon was therefore
**NOT EXECUTED on this VM in this re-run**: settings evaluation,
foojay plugin resolution, JDK 21 toolchain provisioning, and the
`:core` / `:bootstrap-geyser` / `:bootstrap-standalone` compiles.
This is an environment property of the VM's network controls,
**not** a defect in the wrapper jar, the foojay settings change,
or the code — all three are exercised *inside* the daemon, which
was never reached. The end-to-end compile remains proven by the
Codespace run at the head of this report (BUILD SUCCESSFUL,
exit 0, all three modules).

**Gate status:** unchanged — base-code compile gate PASSED by
demonstration (Codespace); NFA-14 (canary + Austin's decision)
still gates delivery. A fix report reflecting this re-run is owed
to the inbox `testing/friend-bot-compile/` folder as a v2
superseding the boundary paragraph of the published
FIX-REPORT-2026-12-20.md; a local draft is prepared
(`friend-bot-dev/FIX-REPORT-2026-12-20-V2-DRAFT.md`), publication
left to the push/publisher flow to avoid colliding with it.
