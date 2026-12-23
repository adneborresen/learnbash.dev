# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/addresses.txt expected=$EXPECTED/addresses.txt
diff -r "$LEARNER_HOME/notes" "$EXPECTED/notes" > /dev/null ||
  fail "Something in ~/notes has changed. Press Reset to get it back, and save the result as ~/addresses.txt."
[ -e "$file" ] || fail "There is no ~/addresses.txt yet."
[ -f "$file" ] || fail "~/addresses.txt should be a file."
[ -s "$file" ] || fail "~/addresses.txt is empty. Was there an error message in the terminal?"
sort "$file" | cmp -s - "$expected" && pass "Sixteen addresses out of the mess, each one once."

grep -q '^ *$' "$file" && fail "~/addresses.txt has an empty line. Every line should be an address."
other=$(grep -m 1 '[^A-Za-z0-9.@_+-]' "$file") &&
  fail "Every line should be only an address. This line has something else on it: $other"
other=$(grep -m 1 '\.$' "$file") && fail "The full stop at the end of a sentence isn't part of the address: $other"
other=$(grep -m 1 '[A-Z]' "$file") && fail "The addresses should be in lower case. This one isn't: $other"
other=$(grep -vxFf "$expected" "$file" | head -n 1)
[ -z "$other" ] || fail "No address in the notes looks exactly like this: $other"
twice=$(sort "$file" | uniq -d | head -n 1)
[ -z "$twice" ] || fail "$twice is in ~/addresses.txt more than once."
fail "~/addresses.txt has $(grep -c . "$file") of the 16 addresses. Missing, for example: $(grep -vxFf "$file" "$expected" | head -n 1)"
