# Running the GEAEX rehearsal

**Scope** — local test tooling for Paper 26.3, with no distribution of game files. This kit does not start a public server or contain credentials, a world, server binaries, game accounts, the website control adapter or any payment code.

## Run a full save and restore

Use an existing trusted Paper installation with an accepted local EULA, the same Java 25 runtime, Python 3.11+ and an empty destination path that does not exist yet. Keep the source outside the destination. On Windows PowerShell with Python and Java on your path, run from the kit directory after substituting your local paths.

```powershell
python -B .\rehearse.py (Get-Command java).Source 'D:\Lab\Paper' 'D:\Lab\FreshRecoveryCheck'
```

The script copies the server runtime, its dependencies and local acceptance record. It creates a new default survival world with an empty allowlist on loopback port 25587. It runs the console list and save commands, stops the process, archives the world and selected configuration, verifies all restored files against their originals, starts the restored copy and stops it. It never copies the source worlds, accounts, plugins or operator list. Paper can still contact its usual upstream services. The script keeps both directories and a local ZIP for inspection. Exit code zero and the final PASS line indicate success. The source and destination paths must be trusted. Keep restored files private.

This verifies a clean-world recovery. A public launch also requires a populated test save with player inventory and any plugin databases backed up together. Confirm the host has capacity before running. On a memory-constrained PC close game clients during the rehearsal. A free local game port, room for two copies of the runtime and a writable new directory are required.

## Run the independent map tests

```powershell
node .\map-test.cjs
```

The Node tests validate a synthetic 80 × 80 frame, both edition labels, coordinate transforms, stale frames, player fields and edge clicks. They do not contact a server. The optional `check.cjs` requires the separate private development hub. With that service running, supply its loopback port as the only argument. It reports whether any terrain is loaded and whether an account is awaiting its first join. Its success does not imply that a user has joined or bought anything.

## Optional terrain sampler

`LabAtlas.java` and `plugin.yml` provide a separate source-only terrain experiment. Compile with a JDK 25 and the matching Paper API on the classpath, bundle the class and descriptor at the JAR root, and load only in a disposable local Paper rehearsal. It requires loopback, online mode and an allowlist, and pauses while any player is online. It writes an 80 × 80 JSON frame near spawn with an empty player list, one chunk snapshot at a time. It serves no HTTP requests, grants no currency and changes no inventory. Unloaded cells are dark. The test harness temporarily loaded spawn chunks in a disposable copy and removed the temporary loads afterward. Never publish raw world data.

## Reading the results

[NetherNet options](NetherNet.md) cover how Bedrock can reach Paper. [Release decisions](README.md) list the limits of the first external test. [Test results](RESULTS.md) separate the observed lab behavior from further release work. Do not route the private lab endpoints through public DNS or an internet tunnel.
