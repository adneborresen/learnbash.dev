# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged orders/1041.txt orders/1042.txt orders/1043.txt orders/1044.txt || fail "The orders have changed. They come from the website like this; press Reset to get them back and change only ~/shipping.sh."
need_script shipping.sh executable

# One run for five orders.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='order() { printf "name: Test\ncountry: %s\ntotal: %s\n" "$2" "$3" > orders/$1.txt; }
  order 1 Norway 20; order 2 Sweden 99; order 3 "New Zealand" 40; order 4 Peru 40; order 5 Australia 100
  for n in 1 2 3 4; do ./shipping.sh orders/$n.txt 2>&1; echo @; done' seconds=15 run_script shipping.sh orders/5.txt
says=$out complaint=${err%%$'\n'*}
for test in \
  "Norway, 20 EUR:6:" \
  "Sweden, 99 EUR:6:Norway is right, so the script no longer treats all countries alike. But is the cause gone, or only this one case?" \
  "New Zealand, 40 EUR:24:Its name consists of two words. Does the whole name arrive in the variable?" \
  "Peru, 40 EUR:15:That is the price for all countries that aren't in the list." \
  "Australia, 100 EUR:0:From 100 EUR on, shipping is free."; do
  IFS=: read -r order price note <<<"$test"
  said=${says%%@*} said=${said%$'\n'} says=${says#*@$'\n'}
  [ "$said" = "Shipping: $price EUR" ] || fail "An order from $order should give: Shipping: $price EUR  The script says: ${said:-nothing}${note:+  $note}${complaint:+ Bash says: ${complaint#*shipping.sh: }}"
done
pass "Every country pays its own price again. The cause was in the first command, not in the list."
