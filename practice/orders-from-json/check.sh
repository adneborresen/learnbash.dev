# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/unpaid.tsv wanted=$EXPECTED/unpaid.tsv tab=$'\t'
unchanged orders.json || fail "~/orders.json has changed. Press Reset to get it back, and save the result as ~/unpaid.tsv."
[ -e "$file" ] || fail "There is no ~/unpaid.tsv yet."
[ -f "$file" ] || fail "~/unpaid.tsv should be a file."
[ -s "$file" ] || fail "~/unpaid.tsv is empty. Was there an error message in the terminal?"
same_text "$file" "$wanted" && pass "Five unpaid orders, ready for the bookkeeper."

line=$(grep -m 1 '^"' "$file") && fail "The lines still have JSON's quotes around them: $line"
while IFS= read -r line || [ -n "$line" ]; do
  [ -n "$line" ] || fail "There is an empty line in ~/unpaid.tsv."
  [[ $line = *"$tab"* ]] || fail "There is no tab between name and total on this line: $line"
  grep -qxF -- "$line" "$wanted" && continue
  name=${line%%"$tab"*} total=${line#*"$tab"}
  status=$(jq -r --arg name "$name" --arg total "$total" '[.orders[] | select(.customer.name == $name and (.total | tostring) == $total) | .status][0] // ""' "$EXPECTED/orders.json")
  [ -z "$status" ] || fail "This order isn't unpaid, its status is $status: $name, $total"
  fail "This line isn't the name and the total of an unpaid order: $line"
done < "$file"
missing=$(grep -vxFf "$file" "$wanted" | head -n 1)
[ -z "$missing" ] || fail "~/unpaid.tsv has $(grep -c . "$file") of the 5 unpaid orders. Missing, for example: ${missing/"$tab"/, }"
[ "$(grep -c . "$file")" = 5 ] || fail "An order is in ~/unpaid.tsv more than once."
fail "The five orders are right, but they should be in the same order as in ~/orders.json."
