# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
labels=$LEARNER_HOME/labels.txt
unchanged addresses.txt || fail "~/addresses.txt has changed. Press Reset to get it back, and save the result as ~/labels.txt."
[ -e "$labels" ] || fail "There is no ~/labels.txt yet."
[ -f "$labels" ] || fail "~/labels.txt should be a file."
[ -s "$labels" ] || fail "~/labels.txt is empty."
same_text "$labels" "$EXPECTED/labels.txt" && pass "24 labels for 24 parcels, and none for the header."

grep -qxF "Name;Street;City" "$labels" && fail "The header Name;Street;City is still in ~/labels.txt, so it would be printed as a label."
found=$(grep -cxFf "$EXPECTED/labels.txt" "$labels")
grep -qF "Amara Okafor" "$labels" || {
  [ "$found" = 23 ] && fail "The header is gone, but so is the first address: Amara Okafor, 12 Mill Lane, Bristol."
}
[ "$found" -ge 24 ] || fail "~/labels.txt has $found of the 24 addresses."
fail "All addresses are there, but ~/labels.txt should have each one once, in the order of the export, and nothing else."
