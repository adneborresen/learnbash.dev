# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/to-approve.txt
unchanged returns.json || fail "~/returns.json has changed. Press Reset to get it back, and write the names to ~/to-approve.txt."
[ -e "$file" ] || fail "There is no ~/to-approve.txt yet."
[ -f "$file" ] || fail "~/to-approve.txt should be a file."
[ -s "$file" ] || fail "~/to-approve.txt is empty. Without the > into the file, what does your command print?"

while IFS= read -r line || [ -n "$line" ]; do
  grep -qxF -- "$line" "$EXPECTED/names" && continue
  [ -n "$line" ] || fail "There is an empty line in ~/to-approve.txt."
  [[ $line != \"* ]] || fail "The names in ~/to-approve.txt still have JSON's quotes around them: $line"
  [[ $line != *[\{\}:,]* ]] || fail "Only names should be in ~/to-approve.txt. There is also: $line"
  value=$(jq -r --arg name "$line" '.[] | select(.customer == $name) | .value' "$EXPECTED/returns.json")
  [ -n "$value" ] || fail "There is no customer with this name in ~/returns.json: $line"
  [ "${value%.*}" != 100 ] || fail "The return of $line is worth exactly 100 euros. Giulia only wants to see those worth more."
  fail "$line is in ~/to-approve.txt, but that return is worth only $value euros."
done < "$file"

found=$(sort -u "$file" | grep -c .)
total=$(grep -c . "$EXPECTED/names")
missing=$(grep -vxFf "$file" "$EXPECTED/names" | head -n 1)
[ -z "$missing" ] || fail "$found of $total names are in ~/to-approve.txt. Missing, for example: $missing"
[ "$(grep -c . "$file")" = "$total" ] || fail "A name is in ~/to-approve.txt more than once."
pass "Six returns for Giulia, and not a single teapot."
