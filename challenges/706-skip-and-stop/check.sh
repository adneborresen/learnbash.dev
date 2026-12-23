# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script load-bike.sh executable

# The check brings its own six cards; 11 and 14 are large.
# shellcheck disable=SC2016 # runs in the copy of the home folder
cards='rm -rf parcels bike; mkdir parcels bike
  for c in "11 large -" "12 small -" "13 small large" "14 large -" "15 small -" "16 small -"; do
    read -r n size note <<<"$c"; printf "size: %s\nnote: %s stamps\n" "$size" "$note" > "parcels/$n.txt"
  done'

# cards_in FOLDER: the numbers of the cards there, "12 13".
cards_in() {
  local card list=""
  for card in "$sandbox/$1"/*; do
    card=${card##*/}
    [ "$card" = "*" ] || list+=${list:+ }${card%.txt}
  done
  echo "$list"
}
list() { echo "Of the cards 11 to 16 (11 and 14 are large), it moved ${loaded:-none}"; }
complaint() {
  local line=${err%%$'\n'*}
  printf '%s' "${line:+  The first error message: ${line#*load-bike.sh: }}"
}

prepare=$cards seconds=15 run_script load-bike.sh 3
loaded=$(cards_in bike)
case $loaded in
  "12 13 15") ;;
  "") fail "./load-bike.sh 3 moved nothing. Is the loop over too early? The first card, 11, is a large parcel, and it should only be skipped.$(complaint)" ;;
  "12 13") fail "./load-bike.sh 3 should move 12, 13 and 15. $(list). Large parcels should be skipped without being counted." ;;
  "12 15 16") fail "./load-bike.sh 3 left card 13 behind. Its size is small; only its note has the word \"large\" in it. Look for the whole line \"size: large\"." ;;
  "12 13 15 16") fail "./load-bike.sh 3 moved four cards. $(list). It should stop when three have been moved." ;;
  *11* | *14*) fail "./load-bike.sh 3 moved a large parcel. $(list)" ;;
  *) fail "./load-bike.sh 3 should move 12, 13 and 15. $(list)$(complaint)" ;;
esac
left=$(cards_in parcels)
[ "$left" = "11 14 16" ] || fail "./load-bike.sh 3 put 12, 13 and 15 on the bike. In ~/parcels, 11, 14 and 16 should be left. There are: ${left:-none}"

prepare=$cards seconds=12 run_script load-bike.sh 6
loaded=$(cards_in bike)
[ "$loaded" = "12 13 15 16" ] || fail "It works for 3. ./load-bike.sh 6 should move all four small parcels. $(list)"
[ -z "$err" ] || fail "With fewer small parcels than asked for, there should be no error message.$(complaint)"
pass "Large parcels wait for the van, and the bike takes exactly as many as it was told."
