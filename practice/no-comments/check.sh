# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/shop-short.conf wanted=$EXPECTED/shop-short.conf
unchanged shop.conf || fail "~/shop.conf has changed. Press Reset to get it back, and save the result as ~/shop-short.conf."
[ -e "$file" ] || fail "There is no ~/shop-short.conf yet."
[ -f "$file" ] || fail "~/shop-short.conf should be a file."
[ -s "$file" ] || fail "~/shop-short.conf is empty. Was there an error message in the terminal?"
same_text "$file" "$wanted" && pass "Twelve lines that count, out of 29."

line=$(grep -m 1 '^[[:space:]]*#' "$file") && fail "There is still a comment in ~/shop-short.conf: $line"
number=$(grep -n -m 1 '^$' "$file") && fail "Line ${number%%:*} of ~/shop-short.conf is empty."
number=$(grep -n -m 1 '^[[:space:]]*$' "$file") && fail "Line ${number%%:*} of ~/shop-short.conf looks empty, but it contains spaces."
other=$(grep -vxFf "$wanted" "$file" | head -n 1)
[ -z "$other" ] || fail "This line isn't exactly as it was in ~/shop.conf: $other"
missing=$(grep -vxFf "$file" "$wanted" | head -n 1)
[ -z "$missing" ] || fail "This line isn't a comment, but it is missing: $missing"
fail "All the settings are there, but not in the same order and number as in ~/shop.conf."
