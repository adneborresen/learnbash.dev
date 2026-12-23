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
# In any order: somebody may have sorted the parcels on the way.
[ "$(sort postage.txt)" = "$(sort "$EXPECTED/postage.txt")" ] && pass "Fourteen prices, and nobody typed a weight."

if [ ! -s postage.txt ]; then
  [ "$(running_command)" != postage.sh ] || fail "~/postage.txt is empty: the script is still waiting for you to type. Get your prompt back, then connect its input to ~/parcels.txt."
  fail "~/postage.txt is empty: no parcels arrived at the input of the script."
fi
cmp -s postage.txt parcels.txt && fail "~/postage.txt is only a copy of ~/parcels.txt. The prices come from ~/postage.sh."
found=$(grep -cxFf postage.txt "$EXPECTED/postage.txt")
[ "$found" = 14 ] || fail "~/postage.txt has the postage for $found of the 14 parcels in ~/parcels.txt."
grep -qvxFf "$EXPECTED/postage.txt" postage.txt || fail "~/postage.txt has $(grep -c '' postage.txt) lines for 14 parcels: some are in it more than once. A single > replaces what is in the file."
fail "All 14 parcels are in ~/postage.txt, but there is something else in it as well. It should have only what the script prints for ~/parcels.txt."
