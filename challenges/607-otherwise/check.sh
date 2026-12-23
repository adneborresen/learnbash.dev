# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged shipped.txt packing.txt || fail "~/shipped.txt or ~/packing.txt has changed. Press Reset to get them back; only ~/order.sh needs a change."
need_script order.sh executable

# One run for several orders: it prints "@4703", then the answer, "@4725", ...
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='for n in 4703 4725 471; do echo "@$n"; ./order.sh "$n"; done; echo "@4712"' seconds=15 run_script order.sh 4712
complaint=${err%%$'\n'*}
expect() { # expect NUMBER ANSWER DESCRIPTION
  local said=${out#*"@$1"$'\n'} lines
  said=${said%%@*} said=${said%$'\n'}
  [ "$said" = "$2" ] && return
  [ -n "$said" ] || fail "Order $1 is $3, but ./order.sh $1 says nothing.${complaint:+ Bash says: ${complaint#*order.sh: }}"
  lines=$(grep -c '' <<<"$said")
  [ "$lines" = 1 ] || fail "Order $1 is $3. ./order.sh $1 prints $lines lines instead of one, beginning with: ${said%%$'\n'*}"
  fail "Order $1 is $3, but ./order.sh $1 says: $said"
}
expect 4703 "Order 4703 has shipped." "only in ~/shipped.txt"
expect 4725 "Order 4725 is being packed." "only in ~/packing.txt"
expect 471 "Order 471 is unknown." "in neither list"
expect 4712 "Order 4712 has shipped." "in both lists, so it has shipped"
pass "Every order gets one clear answer."
