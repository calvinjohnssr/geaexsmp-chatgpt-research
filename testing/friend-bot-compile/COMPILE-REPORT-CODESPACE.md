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
