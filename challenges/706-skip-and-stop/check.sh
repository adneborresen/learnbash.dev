# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script load-bike.sh executable

# The check brings its own seven cards; 11, 14 and 15 are large.
# shellcheck disable=SC2016 # runs in the copy of the home folder
cards='rm -rf parcels bike; mkdir parcels bike
  for c in "11 large -" "12 small -" "13 small large" "14 large -" "15 large -" "16 small -" "17 small -"; do
    read -r n size note <<<"$c"; printf "size: %s\nnote: %s stamps\n" "$size" "$note" > "parcels/$n.txt"
  done'

# Sets $loaded to the cards on the bike: "12 13".
look_at_bike() {
  local card
  loaded=""
  for card in "$sandbox"/bike/*; do
    card=${card##*/}
    [ "$card" = "*" ] || loaded+=${loaded:+ }${card%.txt}
  done
}
list() { echo "Of the cards 11 to 17 (11, 14 and 15 are large), it moved ${loaded:-none}"; }
complaint() {
  local line=${err%%$'\n'*}
  printf '%s' "${line:+  Bash says: ${line#*load-bike.sh: }}"
}

prepare=$cards run_script load-bike.sh 3
look_at_bike
case $loaded in
  "12 13 16") ;;
  "") fail "./load-bike.sh 3 moved nothing. $(list). Is the loop over at the first large parcel?$(complaint)" ;;
  "12 13") fail "./load-bike.sh 3 should move 12, 13 and 16. $(list). Large parcels should be skipped without being counted." ;;
  "12 16 17") fail "./load-bike.sh 3 left card 13 behind. Its size is small; only its note has the word \"large\" in it. Look for the whole line \"size: large\"." ;;
  "12 13 16 17") fail "./load-bike.sh 3 moved four cards. $(list). It should stop when three have been moved." ;;
  *11* | *14* | *15*) fail "./load-bike.sh 3 moved a large parcel. $(list)" ;;
  *) fail "./load-bike.sh 3 should move 12, 13 and 16. $(list)$(complaint)" ;;
esac

prepare=$cards run_script load-bike.sh 6
look_at_bike
[ "$loaded" = "12 13 16 17" ] || fail "It works for 3. ./load-bike.sh 6 should move all four small parcels. $(list)"
[ -z "$err" ] || fail "With fewer small parcels than asked for, there should be no error message.$(complaint)"
pass "Large parcels wait for the van, and the bike takes exactly as many as it was told."
