# GEAEXSMP desktop handoff

Set PACK to the absolute path of this extracted GEAEXSMP folder. Apply each patch once in the matching clean checkout.

## Website

From calvinjohnssr/Geaex.github.io at 663f326, run

    git apply --check "$PACK/website.patch"
    git apply "$PACK/website.patch"
    node tools/status-test.cjs
    python3 tools/validate.py .

The main network indicator is independent of the Java playtest. It reads the snapshot once per load. An open page drops its online or offline claim after 15 minutes from the check. Confirm this proposed cutoff against the checker cadence before release. The snapshot currently says NOT_YET_CHECKED.

Local results were 12 status assertions and 33 validator passes. Chromium showed the unchecked state and playtest copy button at 390 and 1366 pixels without horizontal overflow. Hosted preview review is pending.

## Local Paper experiment

From calvinjohnssr/geaexsmp-chatgpt-research at c4543ac, run

    git apply --check "$PACK/atlas.patch"
    git apply "$PACK/atlas.patch"
    lab=testing/player-hub-crossplay-20261224
    node "$lab/map-test.cjs"
    build=$(mktemp -d)
    javac -d "$build" "$lab/LabAtlas.java" "$PACK/test/Test.java" "$PACK/test/org/bukkit/"*.java "$PACK/test/org/bukkit/plugin/java/JavaPlugin.java"
    (cd "$build" && java -ea Test)

Use JDK 21 or later for this simulation. The test folder contains stand-ins for Bukkit and runs the writer synchronously. Never bundle it with the plugin. The simulation and 14 map checks passed.

LabAtlas waits for all 25 chunks before publishing and resets its scan when a player joins or lab safety checks fail. At 20 ticks per second the scan takes about 2.5 seconds. Unloaded chunks still render dark. For real integration follow RUN.md with JDK 25 and the matching Paper API in a disposable local world. Verify the initial frame, pause and resume, and asynchronous file replacement before adoption. No live game, player account or transaction was tested.
