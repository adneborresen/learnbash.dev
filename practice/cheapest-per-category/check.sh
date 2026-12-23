# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/cheapest.tsv wanted=$EXPECTED/cheapest.tsv tab=$'\t'
unchanged products.json || fail "~/products.json has changed. Press Reset to get it back, and save the result as ~/cheapest.tsv."
[ -e "$file" ] || fail "There is no ~/cheapest.tsv yet."
[ -f "$file" ] || fail "~/cheapest.tsv should be a file."
[ -s "$file" ] || fail "~/cheapest.tsv is empty. Was there an error message in the terminal?"
same_text "$file" "$wanted" && pass "The cheapest product you can buy, for each of the five categories."

line=$(grep -m 1 '^"' "$file") && fail "The lines still have JSON's quotes around them: $line"
declare -A name_of price_of seen
while IFS=$tab read -r category name price; do name_of[$category]=$name price_of[$category]=$price; done < "$wanted"
while IFS= read -r line || [ -n "$line" ]; do
  [ -n "$line" ] || fail "There is an empty line in ~/cheapest.tsv."
  IFS=$tab read -r category name price rest <<<"$line"
  { [ -n "$price" ] && [ -z "$rest" ]; } || fail "This line should have three values with a tab between them, category, name and price: $line"
  [ "$category" != aprons ] || fail "There is no apron available, so the category aprons should be left out."
  [ -n "${name_of[$category]-}" ] || fail "There is no category called $category. Every line starts with the category: $line"
  [ -z "${seen[$category]-}" ] || fail "The category $category is there more than once."
  seen[$category]=1
  if [ "$name" != "${name_of[$category]}" ]; then
    state=$(jq --arg name "$name" '.products[] | select(.name == $name) | .available' "$EXPECTED/products.json")
    [ -n "$state" ] || fail "There is no product called $name."
    [ "$state" = true ] || fail "$name isn't available. Which is the cheapest of the ${category} that are?"
    fail "$name isn't the cheapest of the $category: there is one for less than $price."
  fi
  [ "$price" = "${price_of[$category]}" ] || fail "The price of $name should be written as in the API's answer. Your line says: $price"
done < "$file"
for category in "${!name_of[@]}"; do [ -n "${seen[$category]-}" ] || fail "The category $category is missing in ~/cheapest.tsv."; done
fail "The five products are right. The lines should be sorted by category."
