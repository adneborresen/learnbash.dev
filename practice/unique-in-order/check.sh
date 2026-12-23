# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/parcels.txt wanted=$EXPECTED/parcels.txt
unchanged scans.txt || fail "~/scans.txt has changed. Press Reset to get it back, and save the result as ~/parcels.txt."
[ -e "$file" ] || fail "There is no ~/parcels.txt yet."
[ -f "$file" ] || fail "~/parcels.txt should be a file."
[ -s "$file" ] || fail "~/parcels.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$wanted" && pass "90 parcels, each one once, in the order they came to the ramp."

other=$(grep -vxFf "$wanted" "$file" | head -n 1)
[ -z "$other" ] || fail "~/parcels.txt should have only parcel numbers. This line is something else: ${other:-an empty line}"
grep -q '^$' "$file" && fail "~/parcels.txt has an empty line in it."
twice=$(sort "$file" | uniq -d | head -n 1)
[ -z "$twice" ] || fail "$twice is in ~/parcels.txt $(grep -cxF -- "$twice" "$file") times. Each parcel should be there once."
found=$(grep -c . "$file")
[ "$found" = 90 ] || fail "~/parcels.txt has $found of the 90 parcels. Missing, for example: $(grep -vxFf "$file" "$wanted" | head -n 1)"
# All there, once: the first one that is too early.
early=$(awk 'NR == FNR { place[$0] = FNR; next } place[$0] != FNR { print $0; exit }' "$wanted" "$file")
fail "Every parcel is there once, but not in the order of the first scan: $early is too far up in the list."
