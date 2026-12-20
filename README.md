# WineSpeed

WineSpeed is a Minecraft 1.12.2 Forge mod being developed to apply
Level Up! Reloaded's Brewing Speed skill to Rustic brewing. This initial
scaffold declares both dependencies; binding and acceleration are not
implemented yet.

## Building

Place `Level Up- 2-1.1.23-1.12.jar` and `rustic-1.1.7.jar` in `libs/`.
These dependencies are not distributed with WineSpeed.

Set `JAVA_HOME` to a Java 25 JDK, then run `./gradlew build`. Gradle
uses a Java 8 toolchain to compile the mod. The jar is written to
`build/libs/`.

Run `./gradlew spotlessCheck` to check Google Java Style formatting.

## Pack loading test

With Minecraft closed, run `scripts/pack-run/run.sh` to build WineSpeed
or pass a production jar as its only argument. The test opens a copy of
Prism's RLCraft Dregora v1.2.0-beta-3.1 on a private display. It checks
that Forge reaches the main menu with the candidate, Level Up! Reloaded
and Rustic active, then quits. It does not enter a world.

The runner needs Linux, sway, Xwayland, strace, rsync and unzip. It uses
Flatpak Prism's data directory and legacy Java 8 by default. Override
them with `PACKRUN_PRISM` and `PACKRUN_JAVA` (the executable). Set
`PACKRUN_INSTANCE` to select another pack's Minecraft directory and
`PACKRUN_TIMEOUT` to change the 1800-second game limit.

Each run keeps a fresh copy of the pack (about 3 GB) under `run/pack/`,
including `game.log` and the helper's `instance/packrun.tsv`. Run
`python3 scripts/pack-run/test_verify.py` to test the verifier alone.

## License

WineSpeed is licensed under the Creative Commons
Attribution-NonCommercial 4.0 International license. See `LICENSE`.

Rustic is credited to the-realest-stu in its supplied jar. Level Up!
Reloaded is credited to BeetoGuy. Both projects remain the work of their
respective authors.

The pack launcher and headless display scripts were adapted from
[Dino-Yoshi's Immersive Enchanting Legacy](https://github.com/Dino-Yoshi/immersive-enchanting-legacy)
under CC BY-NC 4.0.
