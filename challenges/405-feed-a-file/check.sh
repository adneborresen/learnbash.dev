# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
unchanged postage.sh || fail "~/postage.sh was changed. Press Reset to get the original back; the task needs only the way you run it."
if ! unchanged parcels.txt; then
  [ -s parcels.txt ] || fail "~/parcels.txt is empty now: the list of parcels is lost. Press Reset, and save the answers in a different file."
  fail "~/parcels.txt was changed. Press Reset to get the list back, and save the answers in ~/postage.txt."
fi
[ -e postage.txt ] || fail "There is no ~/postage.txt yet."
[ -f postage.txt ] || fail "~/postage.txt should be a file."
same_text postage.txt "$EXPECTED/postage.txt" && pass "Fourteen prices, and nobody typed a weight."

[ -s postage.txt ] || fail "~/postage.txt is empty: the script had no parcels to work with. What did it read?"
cmp -s postage.txt parcels.txt && fail "~/postage.txt is only a copy of ~/parcels.txt. The prices come from ~/postage.sh."
found=$(grep -cxFf "$EXPECTED/postage.txt" postage.txt)
[ "$found" -ge 14 ] || fail "~/postage.txt has the postage for $found of the 14 parcels in ~/parcels.txt."
fail "All 14 parcels are in ~/postage.txt, but there is something else in it as well. It should be exactly what the script prints for ~/parcels.txt."
