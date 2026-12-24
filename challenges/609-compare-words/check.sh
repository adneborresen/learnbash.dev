# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script courier.sh executable

# One run for all words: the outputs are separated by lines with "@".
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='echo "green door" > todays-word.txt
  for w in "green door" green "Green door" "*" "red window" ""; do ./courier.sh "$w" 2>&1; echo @; done
  ./courier.sh 2>&1; echo @
  : > todays-word.txt' seconds=15 run_script courier.sh ""

right="Correct. Hand over the parcels." wrong="Wrong word." ask="Which word?"
next() { said=${out%%@*} said=${said%$'\n'} out=${out#*@$'\n'}; }
day='The word of the day is "green door".'

next
[ "$said" = "$right" ] || fail "$day ./courier.sh \"green door\" should print: $right  It printed: ${said:-nothing}"
for given in green "Green door"; do
  next
  [ "$said" != "$right" ] || fail "$day But \"$given\" is accepted too."
  [ "$said" = "$wrong" ] || fail "$day For \"$given\" the script should print: $wrong  It printed: ${said:-nothing}"
done
next
[ "$said" != "$right" ] || fail "Somebody who says * gets the parcels. On the right of ==, a variable without quotes is a pattern: put double quotes around it."
next
[ "$said" = "$wrong" ] || fail "$day For \"red window\" the script should print: $wrong  It printed: ${said:-nothing}"
for given in '""' ""; do
  next
  [ "$said" = "$ask" ] || fail "./courier.sh ${given:+$given }(no word) should print: $ask  It printed: ${said:-nothing}"
done
[ "$out" != "$right" ] || fail "When ~/todays-word.txt is empty, an empty word is accepted. Look at the empty word before you compare."
[ "$out" = "$ask" ] || fail "When ~/todays-word.txt is empty, ./courier.sh \"\" should still print: $ask  It printed: ${out:-nothing}"
pass "Only the word of the day opens the door, and silence never does."
