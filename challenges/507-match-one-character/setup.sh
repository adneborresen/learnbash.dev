# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p lists/kofi lists/mei
cd lists || exit 1
# One awk instead of many small programs: each one is slow to start in the emulator.
awk 'BEGIN {
  for (n = 1; n <= 14; n++) if (n != 4 && n != 7) {
    file = "aisle-" n ".txt"
    printf "Counting list aisle %s\nShelves: %s\nCounted by:\n", n, n * 7 % 5 + 4 > file
  }
  for (n = 1; n <= 8; n++) {
    rack = substr("ABCDEFGH", n, 1)
    file = "rack-" rack ".txt"
    printf "Counting list rack %s\nCounted by:\n", rack > file
  }
}'
printf 'Aisles 4 and 7 are being rebuilt.\n' > aisle-map.txt
printf 'Racks B, D and E hold heavy goods. Use the lift.\n' > rack-BDE.txt
mkdir -p "$EXPECTED/lists"
cp ./*.txt "$EXPECTED/lists/"
fix_owner
