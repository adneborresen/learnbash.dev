# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/damage.txt wanted=$EXPECTED/damage.txt
unchanged inventory.txt || fail "~/inventory.txt has changed. Press Reset to get it back, and save the list as ~/damage.txt."
[ -e "$file" ] || fail "There is no ~/damage.txt yet."
[ -f "$file" ] || fail "~/damage.txt should be a file."
[ -s "$file" ] || fail "~/damage.txt is empty: the condition wasn't true for any line. Does awk know that the fields end at a ; and is the name of the room in double quotes?"
same_text "$file" "$wanted" && pass "7 things from hall A, together worth 39,649 euros. Now the insurance company can start."

line=$(grep -vxFf "$wanted" "$file" | head -n 1)
if [ -n "$line" ]; then
  if ! grep -qxFe "$line" "$EXPECTED/inventory.txt"; then
    [[ $line != *" Hall A "* ]] || fail "This line isn't in ~/inventory.txt as it stands here: $line  Did a single = write something into the line? To compare, use =="
    fail "~/damage.txt should have complete lines of ~/inventory.txt. This one is different: $line"
  fi
  IFS=';' read -r item room _ value <<<"$line"
  [ "$room" = "Hall A" ] || fail "~/damage.txt has something in it that wasn't in Hall A, but in this room: $room ($item)"
  # Too much and too little at once: that's what a comparison of text looks like.
  if ! grep -qF ';10400' "$file"; then
    fail "$item is worth $value, which isn't 1500 or more, and the forklift for 10400 is missing. That happens when numbers are compared as text."
  fi
  fail "~/damage.txt has something in it that is worth less than 1500: $item, $value"
fi
line=$(grep -vxFf "$file" "$wanted" | head -n 1)
[[ $line != *';1500' ]] || fail "The scale for 1500 is missing. \"1500 or more\" includes 1500 itself."
[ -z "$line" ] || fail "~/damage.txt has $(sort -u "$file" | grep -c .) of the 7 lines. One that is missing: $line"
fail "~/damage.txt should have each of the 7 lines once, in the order of the inventory, and no empty lines."
