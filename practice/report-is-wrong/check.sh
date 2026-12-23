# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged orders.csv || fail "~/orders.csv has changed. Press Reset to get it back: the orders are right, only the report isn't."
need_script large-orders.sh executable

# try AMOUNT [CODE]: compares the report with the right one; CODE changes the copy of the home
# folder first. The order of the shops doesn't matter.
try() {
  local amount=$1 tried="${2:+With other orders, }./large-orders.sh $1" line name
  seconds=15 prepare=${2-} run_script large-orders.sh "$amount"
  awk -F , -v min="$amount" '
    { count[$2] += 0 }
    $3 + 0 >= min + 0 { count[$2]++; total[$2] += $3 }
    END { for (shop in count) printf "%s: %d orders, %.2f\n", shop, count[shop], total[shop] }' "$sandbox/orders.csv" | sort > /run/learnbash/right.txt
  [ "$(sort <<<"$out")" = "$(cat /run/learnbash/right.txt)" ] && return
  [ -n "$out" ] || fail "$tried printed nothing.${err:+ It said: ${err%%$'\n'*}}"
  while IFS= read -r line; do
    name=${line%%:*}
    grep -qxF -- "$line" <<<"$out" && continue
    grep -q "^$name:" <<<"$out" || fail "$tried has no line for the shop $name."
    fail "$tried says \"$(grep -m 1 "^$name:" <<<"$out")\". The orders of $name add up to something else."
  done < /run/learnbash/right.txt
  while IFS= read -r line; do
    grep -qxF -- "$line" /run/learnbash/right.txt || fail "$tried has a line that isn't about a shop: $line"
  done <<<"$out"
  fail "$tried has $(grep -c . <<<"$out") lines. There should be one for each of the $(grep -c . /run/learnbash/right.txt) shops."
}

try 250
# Names within names, two spaces in a row, and numbers with one to four digits.
try 89.5 "printf '%s\n' '1,Rio de Janeiro,89.50' '2,Rio,8.00' '3,Rio de Janeiro,100.00' '4,Porto,89.49' '5,San  Remo,700' '6,Rio,1000' '7,Rio de Janeiro,9' > orders.csv"
pass "Every shop is there once, and every order is counted by its amount."
