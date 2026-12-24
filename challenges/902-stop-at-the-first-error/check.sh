# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script update-site.sh executable

# One run for five deliveries. What each one leaves behind goes into files:
# its output, its exit status, the first line of a-to-z.txt, and sold-out.txt.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf deliveries; mkdir -p site deliveries/{none,no-prices,no-products,some}
  for d in none no-prices; do printf "scarf, wool\nhat, felt\n" > deliveries/$d/products.txt; done
  printf "scarf, wool\nhat, felt, sold out\n" > deliveries/some/products.txt
  for d in none some no-products; do echo "hat 30.00" > deliveries/$d/prices.txt; done
  for d in no-products no-prices none; do
    for f in products prices sold-out a-to-z; do echo old > site/$f.txt; done
    ./update-site.sh $d > $d.out 2> $d.err; status=$?
    read -r list < site/a-to-z.txt
    sold=empty; [ -s site/sold-out.txt ] && sold=full
    echo "$status $sold $list" > $d.result
  done
  rm site/a-to-z.txt; mkdir site/a-to-z.txt
  ./update-site.sh none > late.out 2> /dev/null; echo "$?" > late.status
  rmdir site/a-to-z.txt' seconds=15 run_script update-site.sh some

# updated: "Site updated." is a line of the output.
updated() { [[ $'\n'$out$'\n' == *$'\n'"Site updated."$'\n'* ]]; }
if ! updated || [ "$status" != 0 ]; then
  err=${err%%$'\n'*}
  fail "Everything is there and one product is sold out: the script should print Site updated. and end with 0. It printed: ${out:-nothing}  It ended with $status.${err:+ Bash says: ${err#*update-site.sh: }}"
fi
[ "$(<"$sandbox/site/sold-out.txt")" = "hat, felt, sold out" ] || fail "One product in the delivery is sold out, but it isn't in ~/site/sold-out.txt."

# load NAME: the results of that delivery in $out, $status, $sold and $list.
load() {
  out=$(<"$sandbox/$1.out")
  read -r status sold list < "$sandbox/$1.result"
}

load no-prices
[[ $out != *"Site updated"* ]] || fail "A delivery without prices.txt: cp fails, but the script goes on and says: Site updated."
[ "$list" = old ] || fail "A delivery without prices.txt: the script no longer says Site updated, but it still goes on after the failure and writes a-to-z.txt."
[ "$status" != 0 ] || fail "A delivery without prices.txt: the script stops, but with exit status 0. That means success."

load no-products
[[ $out != *"Site updated"* ]] || fail "It stops if prices.txt is missing. But if products.txt is missing, it goes on and says: Site updated."
[ "$status" != 0 ] || fail "A delivery without products.txt: the script stops, but with exit status 0. That means success."

out=$(<"$sandbox/late.out") status=$(<"$sandbox/late.status")
[[ $out != *"Site updated"* ]] || fail "It stops if cp fails. But if ~/site/a-to-z.txt can't be written, the script goes on and says: Site updated."
[ "$status" != 0 ] || fail "If ~/site/a-to-z.txt can't be written, the script stops, but with exit status 0. That means success."

load none
[ "$list" != old ] || fail "It stops when a file is missing. But with a complete delivery and nothing sold out, it stops as well: grep reports \"nothing found\" with status 1."
if ! updated || [ "$status" != 0 ]; then
  fail "A complete delivery with nothing sold out should end with Site updated. and status 0. It printed: ${out:-nothing}  It ended with $status."
fi
[ "$sold" = empty ] || fail "When nothing is sold out, ~/site/sold-out.txt should be empty. It isn't."
[ "$list" = "hat, felt" ] || fail "~/site/a-to-z.txt should list the products of the delivery from A to Z. Its first line is: $list"
pass "It stops at a real failure, and carries on when nothing is sold out."
