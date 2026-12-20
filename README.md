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

## License

WineSpeed is licensed under the Creative Commons
Attribution-NonCommercial 4.0 International license. See `LICENSE`.

Rustic is credited to the-realest-stu in its supplied jar. Level Up!
Reloaded is credited to BeetoGuy. Both projects remain the work of their
respective authors.
