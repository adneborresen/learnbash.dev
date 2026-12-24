# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/report.txt
unchanged invoices.csv || fail "~/invoices.csv has changed. Press Reset to get it back, and save the table as ~/report.txt."
[ -e "$file" ] || fail "There is no ~/report.txt yet."
[ -f "$file" ] || fail "~/report.txt should be a file."
[ -s "$file" ] || fail "~/report.txt is empty. Try the command without the arrow first, and look for error messages."

mapfile -t want < "$EXPECTED/report.txt"
mapfile -t got < "$file"
grep -q '^supplier' "$file" && fail "The old header line of the file is still in the report. It is line 1 of ~/invoices.csv."
[[ ${got[0]} == *Supplier*Amount* ]] || fail "~/report.txt should begin with the titles Supplier and Amount. It begins with \"${got[0]:0:60}\"."
((${#got[0]} < 60)) || fail "Everything is on one long line. printf only begins a new line where the format has a \\n."
[ "$(grep -c Supplier "$file")" = 1 ] || fail "The titles are in the report $(grep -c Supplier "$file") times. They should be printed once, before the first line is read."
for i in "${!want[@]}"; do
  line=${got[i]-}
  while [ "$line" != "${line%[ $'\r']}" ]; do line=${line%?}; done # spaces at the end can't be seen
  [ "$line" != "${want[i]}" ] || continue
  read -r -a words <<<"$line"
  read -r -a wanted <<<"${want[i]}"
  about="Line $((i + 1)) should be \"${want[i]}\". It is \"$line\"."
  if [ "${words[*]}" = "${wanted[*]}" ]; then
    # A web page shows several spaces as one, so each gets a dot.
    fail "Line $((i + 1)) has the right text, but not the right spaces. With a · for each space, it should be: ${want[i]// /·}  It is: ${line// /·}"
  fi
  [ -n "$line" ] || fail "~/report.txt has ${#got[@]} lines. It should have ${#want[@]}: the titles and $((${#want[@]} - 1)) invoices."
  fail "$about"
done
((${#got[@]} == ${#want[@]})) || fail "~/report.txt should end after the last invoice, \"${want[-1]}\". After it comes \"${got[${#want[@]}]}\"."
pass "Titles, straight columns and two decimals everywhere. Ms Okafor signs."
