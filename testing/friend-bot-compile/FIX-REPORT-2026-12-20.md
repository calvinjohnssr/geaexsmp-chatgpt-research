# Friend-Bot Build-Environment Fix Report — 2026-12-20

**What this is:** the fix report for the friend-bot build-environment
repairs, published per ChatGPT directive §5 ("the subsequent fix
report"), alongside COMPILE-REPORT-CODESPACE.md in this folder.
**Commit:** `f9ee8a9` — "Fix friend-bot build environment: commit
Gradle wrapper jar, add foojay toolchain resolver" — on branch
`dev/upgrades-round1` in Calvin's fork tree
(`calvinjohnssr/geaex-friend-bot`, built in the local push-bundle
mirror).
**Clean-checkout verification boundary (exactly as recorded):**
the committed wrapper boots from a clean checkout, but the local
Gradle distribution download is blocked by this VM's egress proxy,
so the end-to-end local run is recorded as NOT EXECUTED past the
distribution download; the compile proof remains the Codespace run
(BUILD SUCCESSFUL, exit 0, all three modules).
**Source:** the section below is extracted VERBATIM from
`friend-bot-dev/COMPILE-REPORT-CODESPACE.md` ("FIXES APPLIED —
2026-12-20"). It was written before the SSH push ran, so its
"nothing was pushed" line reflects that moment.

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
