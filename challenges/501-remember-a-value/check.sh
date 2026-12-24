# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
code=TRK-2027-0314-LIS-88412
parcels=$LEARNER_HOME/parcels
log=$parcels/log.txt

# The usual slips each leave their own trace.
if [ ! -d "$parcels/$code" ]; then
  [ -e "$parcels/\$code" ] && fail "~/parcels has a folder named \$code: the variable's name, not its value. Single quotes stop Bash from filling it in."
  [ -e "$parcels/code" ] && fail "~/parcels has a folder named code. To get the value instead of the word, put a \$ in front: \$code"
  [ -e "$parcels/label.txt" ] && fail "label.txt landed in ~/parcels itself, so \$code was empty. What does echo \$code print?"
  [ -e "$LEARNER_HOME/$code" ] && fail "$code is in your home folder. It belongs in ~/parcels."
  [ -e "$parcels/$code" ] && fail "~/parcels/$code should be a folder."
  for folder in "$parcels"/*/; do
    name=$(basename "$folder")
    case $name in
      TRK-2027-0312-OSL-88397 | TRK-2027-0313-ROM-88405) ;;
      *) fail "~/parcels has a new folder $name. That isn't the code from the goal: compare them bit by bit." ;;
    esac
  done
  fail "There is no folder ~/parcels/$code yet."
fi

label=$parcels/$code/label.txt
[ -f "$label" ] || fail "The parcel's folder is there. Its label.txt is still missing."
[ "$(cat "$label")" = "Parcel $code" ] || {
  first=$(head -n 1 "$label")
  [ "$first" = "Parcel $code" ] && fail "label.txt has the right line, but it isn't the only one. Write it once more with >, which replaces what was there."
  fail "label.txt should contain only this line: Parcel $code  Its first line is: ${first:-empty}"
}

[ -f "$log" ] || fail "~/parcels/log.txt is gone. Press Reset to get it back."
[ "$(head -n 2 "$log")" = "$(cat "$EXPECTED/parcels/log.txt")" ] ||
  fail "The earlier lines of ~/parcels/log.txt are gone or changed. Press Reset, then add your line with >>"
added=$(tail -n +3 "$log")
[ -n "$added" ] || fail "Folder and label are ready. ~/parcels/log.txt doesn't have the new line yet."
[ "$added" = "$code packed" ] ||
  fail "After the two earlier lines, log.txt should have only: $code packed  It has: ${added//$'\n'/ / }"
pass "The same code in all three places. The parcel for Lisbon is on its way."
