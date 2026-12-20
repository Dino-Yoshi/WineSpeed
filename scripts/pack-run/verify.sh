#!/bin/sh
set -eu
cd "$1"
if [ -d crash-reports ] && [ -n "$(find crash-reports -type f -print -quit)" ]; then
  echo "Minecraft wrote a crash report" >&2
  exit 1
fi
if [ ! -s logs/latest.log ] || [ ! -s packrun.tsv ]; then
  echo "Missing game log or main menu record" >&2
  exit 1
fi
awk -F '\t' '
  BEGIN {
    expected["winespeed"] = "winespeed-candidate.jar"
    expected["levelup2"] = "Level Up- 2-1.1.23-1.12.jar"
    expected["rustic"] = "rustic-1.1.7.jar"
  }
  NF != 3 || !($1 in expected) || !$2 || expected[$1] != $3 {
    print "Unexpected mod record: " $0
    failed = 1
    next
  }
  { print "Loaded " $1 " from " $3; delete expected[$1] }
  END {
    for (id in expected) {
      print "Missing active mod: " id
      failed = 1
    }
    exit failed
  }
' packrun.tsv
echo "PASS: WineSpeed reached the main menu with both dependencies"
