# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/arrivals.txt wanted=$EXPECTED/arrivals.txt
unchanged clock.txt || fail "~/clock.txt has changed. Press Reset to get it back, and save the result as ~/arrivals.txt."
[ -e "$file" ] || fail "There is no ~/arrivals.txt yet."
[ -f "$file" ] || fail "~/arrivals.txt should be a file."
[ -s "$file" ] || fail "~/arrivals.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$wanted" && pass "$(grep -c . "$wanted") times and names, neatly in a row. Rania's program is happy."

mapfile -t got < "$file"
mapfile -t want < "$wanted"
mapfile -t original < "$EXPECTED/clock.txt"
for i in "${!want[@]}"; do
  line=${got[i]-} time=${want[i]% *} name=${want[i]#* }
  [ "$line" != "${want[i]}" ] || continue
  case $line in
    '') ((i < ${#got[@]})) || fail "There are ${#want[@]} lines in ~/clock.txt. In ~/arrivals.txt there are ${#got[@]}."
      fail "Line $((i + 1)) of ~/arrivals.txt is empty. It should be: ${want[i]}" ;;
    "${original[i]}") fail "~/arrivals.txt has complete lines in it. Only the time and the name are wanted: ${want[i]}" ;;
    "$name $time") fail "Line $((i + 1)) is \"$line\". The time should come first, and then the name." ;;
    "$time$name" | "$name$time") fail "Line $((i + 1)) is \"$line\". There should be a space between the time and the name. In awk, that's what the comma is for." ;;
    "$time" | "$name") fail "Line $((i + 1)) is \"$line\". Both are wanted, first the time and then the name." ;;
  esac
  fail "Line $((i + 1)) should be \"${want[i]}\". It is \"$line\"."
done
fail "There are ${#want[@]} lines in ~/clock.txt. In ~/arrivals.txt there are ${#got[@]}."
