# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
year=$LEARNER_HOME/2027
[ -d 2026 ] || fail "The folder ~/2026 is gone. Press Reset to get it back."
[ -z "$(diff -r 2026 "$EXPECTED/2026" 2>&1)" ] || fail "~/2026 has changed. Press Reset to get it back, and only add the folders for 2027."
[ -e "$year" ] || fail "There is no folder ~/2027 yet."
[ -d "$year" ] || fail "~/2027 should be a folder."

[ ! -e "$year/1" ] || fail "~/2027 has a folder called 1. The months should have two digits: 01."
[ ! -e "$year/2026" ] || fail "All of ~/2026 is inside ~/2027 now. The months should be directly in ~/2027."
file=$(find "$year" ! -type d | sort | head -n 1)
[ -z "$file" ] || fail "The new folders should be empty, but there is a file: ~/${file#"$LEARNER_HOME/"}"

found=0 missing=
for folder in "$year"/{01..12}/{invoices,receipts}; do
  if [ -d "$folder" ]; then found=$((found + 1)); else missing=${missing:-$folder}; fi
done
other=$(find "$year" -mindepth 1 | grep -vE '/2027/(0[1-9]|1[0-2])(/(invoices|receipts))?$' | sort | head -n 1)
[ -z "$other" ] || fail "~/2027 should have only the folders described. This one is something else: ~/${other#"$LEARNER_HOME/"}"
[ "$found" = 24 ] || fail "$found of the 24 folders for invoices and receipts are there. Missing, for example: ~/${missing#"$LEARNER_HOME/"}"
pass "Twelve months, 24 empty folders. The new year can begin."
