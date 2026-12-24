# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
script=$LEARNER_HOME/close-day.sh
[ -f "$script" ] || fail "There is no ~/close-day.sh any more. Press Reset to get it back."
# (need_script reads the script like bash -n, too. Here the message is the point.)
if ! problem=$(bash -n "$script" 2>&1); then
  problem=${problem%%$'\n'*}
  fail "Bash can't read the whole script yet. The next thing it stops at: ${problem#"$script: "}"
fi
need_script close-day.sh executable

# A quiet day and a good day.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf today archive; mkdir today archive
  echo "web 1 mug" > today/web.txt; echo "phone 2 tray" > today/phone.txt; echo "shop 3 bowl" > today/shop.txt
  ./close-day.sh > quiet.out 2>&1
  printf "web 4 mug\nweb 5 mug\nweb 6 mug\n" > today/web.txt; echo "phone 7 tray" > today/phone.txt
  printf "shop 8 bowl\nshop 9 bowl\n" > today/shop.txt' seconds=15 run_script close-day.sh
complaint=${err%%$'\n'*}

# expect SAID FIRST-LINE ORDERS
expect() {
  local line rest=$1 said
  for line in "$2" "Archived: web" "Archived: phone" "Archived: shop" "The day is closed. Good night!"; do
    said=${rest%%$'\n'*}
    [ "$said" = "$line" ] || fail "Bash can read the script now. But on a day with $3 orders it should print: $line  It printed: ${said:-nothing}${complaint:+  Bash says: ${complaint#*close-day.sh: }}"
    rest=${rest#"$line"} rest=${rest#$'\n'}
  done
  [ -z "$rest" ] || fail "Bash can read the script now. But on a day with $3 orders it prints more than it should: ${rest%%$'\n'*}"
}
expect "$(<"$sandbox/quiet.out")" "Orders today: 3" 3
expect "$out" "A good day: 6 orders." 6
[ "$(<"$sandbox/archive/web.txt")" = $'web 4 mug\nweb 5 mug\nweb 6 mug' ] || fail "It prints the right lines, but ~/archive/web.txt doesn't hold the orders from the web."
[ ! -e "$sandbox/today/web.txt" ] || fail "It prints the right lines, but today's orders are still in ~/today."

# The learner's own orders: still in ~/today, or in the lists of the archive.
# If half of the broken script ran, they are in neither.
orders=$(cat "$LEARNER_HOME"/today/*.txt "$LEARNER_HOME"/archive/{web,phone,shop}.txt 2> /dev/null | grep -c " 104[1-6] ")
if ((orders < 6)); then
  pass "The script is right now. On this machine it ran too early or once too often, though: the orders of today are gone."
fi
pass "All three mistakes found, and no order was lost."
