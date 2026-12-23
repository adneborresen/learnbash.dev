# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
print=$LEARNER_HOME/print.txt
unchanged route.txt || fail "~/route.txt has changed. Press Reset to get it back, and save the text under another name: ~/print.txt."
if [ ! -f "$print" ]; then
  [ -f "$LEARNER_HOME/notes/print.txt" ] && fail "Your print.txt is in ~/notes. It should be directly in the home folder: ~/print.txt."
  fail "There is no ~/print.txt yet."
fi
same_text "$print" "$EXPECTED/print.txt" && pass "24 delivery notes in one go, in the order Gabriela drives."

[ -s "$print" ] || fail "~/print.txt is empty. The names in the list only work from your home folder, because they begin with notes/."
if grep -qE '(^|[ /])notes/[0-9]+\.txt' "$print"; then
  fail "~/print.txt has the names of the notes in it. What should be there is the text inside those files."
fi
notes=$(grep -c '^Delivery note ' "$print")
case $notes in
  0) fail "~/print.txt has no delivery note in it. It begins with: $(head -n 1 "$print")" ;;
  1) fail "~/print.txt has only one delivery note in it. There are 24 on the route." ;;
  24) ;;
  40) fail "~/print.txt has all 40 notes in it. Only the 24 on today's route are wanted." ;;
  *) fail "~/print.txt has $notes delivery notes in it. There are 24 on the route." ;;
esac
grep '^Delivery note ' "$print" > "$EXPECTED/order"
if ! grep '^Delivery note ' "$EXPECTED/print.txt" | cmp -s - "$EXPECTED/order"; then
  n=0
  while read -r have && read -r want <&3; do
    n=$((n + 1))
    [ "$have" = "$want" ] || fail "There are 24 notes in ~/print.txt, but they are not in the order of the route. Number $n is ${have#Delivery }, and it should be ${want#Delivery }."
  done < "$EXPECTED/order" 3< <(grep '^Delivery note ' "$EXPECTED/print.txt")
fi
fail "All 24 notes are there and in the right order. But ~/print.txt has other lines in it as well, or some are missing. It should be nothing but the notes."
