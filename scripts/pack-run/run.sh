#!/bin/sh
# Run a production jar in an isolated copy of Dregora beta 3.1.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
prism=${PACKRUN_PRISM:-$HOME/.var/app/org.prismlauncher.PrismLauncher/data/PrismLauncher}
instance=${PACKRUN_INSTANCE:-$prism/instances/RLCraft Dregora v1.2.0-beta-3.1/minecraft}
java=${PACKRUN_JAVA:-$prism/java/jre-legacy/bin/java}
timeout_seconds=${PACKRUN_TIMEOUT:-1800}

fail() {
  echo "$@" >&2
  exit 1
}

[ "$#" -le 1 ] || fail "usage: $0 [candidate.jar]"
candidate=
if [ -n "${1:-}" ]; then
  [ -f "$1" ] || fail "no candidate jar at $1"
  candidate=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
fi

# The game must not be open: the copy and the game would compete for memory and the GPU.
if ps -eo comm,args | awk '$1=="java" && / (net.minecraft.launchwrapper.Launch|org.prismlauncher.EntryPoint)( |$)/ { found=1 } END { exit !found }'; then
  fail "Minecraft is running; close it first"
fi
[ -d "$instance/mods" ] || fail "no instance at $instance"

case $timeout_seconds in
  ''|*[!0-9]*) fail "PACKRUN_TIMEOUT must be a positive number of seconds" ;;
esac
[ "$timeout_seconds" -gt 0 ] || fail "PACKRUN_TIMEOUT must be positive"
"$java" -version 2>&1 | grep -q 'version "1\.8\.' || fail "set PACKRUN_JAVA to Java 8"

if [ -z "$candidate" ]; then
  (cd "$repo" && ./gradlew --quiet --console=plain build)
  version=$(sed -n 's/^mod_version=//p' "$repo/gradle.properties")
  candidate=$repo/build/libs/winespeed-$version.jar
fi
[ -f "$candidate" ] || fail "missing candidate $candidate"

echo "== building the helper mod"
(cd "$repo" && ./gradlew -p "$here/helper" --quiet --console=plain build)
helper=$here/helper/build/libs/packrun-1.0.0.jar

mkdir -p "$repo/run/pack"
run=$(mktemp -d "$repo/run/pack/run.XXXXXXXX")
work=$run/instance
echo "== copying the pack to $work"
rsync -rt --exclude /saves --exclude /logs --exclude /crash-reports --exclude /screenshots \
  --exclude /packrun.tsv --exclude '/mods/winespeed*.jar' --exclude '/mods/packrun*.jar' \
  "$instance/" "$work/"
(cd "$work/mods" && sha1sum -c "$here/expected-jars.sha1")
cp "$candidate" "$work/mods/winespeed-candidate.jar"
cp "$helper" "$work/mods/"

natives=$run/natives
if [ ! -d "$natives" ]; then
  mkdir -p "$natives"
  for jar in \
    org/lwjgl/lwjgl/lwjgl-platform/2.9.4-nightly-20150209/lwjgl-platform-2.9.4-nightly-20150209-natives-linux.jar \
    net/java/jinput/jinput-platform/2.0.5/jinput-platform-2.0.5-natives-linux.jar; do
    (cd "$natives" && unzip -qo "$prism/libraries/$jar" '*.so')
  done
fi
classpath=$(grep -v '^#' "$here/classpath.txt" | sed "s|^|$prism/libraries/|" | paste -sd: -)

echo "== starting Minecraft (output in $run/game.log)"
cd "$work"
"$repo/scripts/run-headless.sh" timeout --kill-after=30 "$timeout_seconds" \
  "$java" -Xms2G -Xmx7168m \
  -Djava.library.path="$natives" \
  -Dfml.ignoreInvalidMinecraftCertificates=true -Dfml.ignorePatchDiscrepancies=true \
  -cp "$classpath" net.minecraft.launchwrapper.Launch \
  --username PackRun --uuid 00000000000000000000000000000000 --accessToken 0 --userType legacy \
  --version 1.12.2 --versionType Forge --gameDir "$work" \
  --assetsDir "$prism/assets" --assetIndex 1.12 --width 854 --height 480 \
  --tweakClass net.minecraftforge.fml.common.launcher.FMLTweaker \
  >"$run/game.log" 2>&1 </dev/null || {
    status=$?
    echo "Minecraft launch exited with $status; see $run/game.log" >&2
    exit "$status"
  }
"$here/verify.sh" "$work"
