# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged new-products.txt "photos/Oak shelf.jpg" "photos/Desk lamp.jpg" "photos/Wool blanket.jpg" ||
  fail "~/new-products.txt or a photo has changed. Press Reset to get them back; only ~/photo-check.sh needs a change."
need_script photo-check.sh executable

# One run for two lists: first one where every photo is there, then one with gaps.
prepare='printf "Desk lamp\nOak shelf\n" > new-products.txt; ./photo-check.sh 2>&1; echo @
  printf "Garden bench\nDesk lamp\nCup, white\nOak shelf\nBig salad bowl\nVase\n" > new-products.txt' \
  seconds=20 run_script photo-check.sh
full=${out%%@*} out=${out#*@} out=${out#$'\n'}
want=("Photos missing: 4" "- Garden bench" "- Cup, white" "- Big salad bowl" "- Vase")
mapfile -t got <<<"$out"
for i in "${!want[@]}"; do
  [ "${got[i]-}" != "${want[i]}" ] || continue
  fail "With a list of 6 products, 4 of them without a photo, line $((i + 1)) should be: ${want[i]}  It is: ${got[i]:-empty}${err:+  Bash says: ${err%%$'\n'*}}"
done
[ "${#got[@]}" = 5 ] || fail "With 4 photos missing there should be 5 lines. There are ${#got[@]}, and the last one is: ${got[-1]}"
full=${full%$'\n'}
if [ "$full" != "Photos missing: 0" ]; then
  title=${full%%$'\n'*} rest=${full#*$'\n'}
  [ "$title" = "Photos missing: 0" ] || fail "If every product has a photo, the only line should be: Photos missing: 0  It is: ${title:-empty}"
  fail "If every product has a photo, the only line should be: Photos missing: 0  After it came: ${rest:-an empty line}"
fi
pass "The number first, then the names. Ioana sees at a glance what's waiting."
