# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/averages.txt wanted=$EXPECTED/averages.txt
unchanged sales.csv || fail "~/sales.csv has changed. Press Reset to get it back, and save the result as ~/averages.txt."
[ -e "$file" ] || fail "There is no ~/averages.txt yet."
[ -f "$file" ] || fail "~/averages.txt should be a file."
[ -s "$file" ] || fail "~/averages.txt is empty. Was there an error message in the terminal?"
same_text "$file" "$wanted" && pass "Six shops, six averages, in order."

grep -qE '^(shop|date);' "$file" && fail "The header of ~/sales.csv is in the result, as if it were a shop."
problem=$(awk -F ';' '
  FILENAME == ARGV[1] { average[$1] = $2; next }
  FILENAME == ARGV[2] { if (FNR > 1) { sum[$2] += $3; days[$2]++ }; next }
  /^[ \t]*$/ { print "~/averages.txt has an empty line in it."; exit }
  /^[ \t]*;/ { print "There is no name of a shop at the start of this line: " $0 "  Where does a column end in ~/sales.csv?"; exit }
  NF != 2 { print "A line should be the name of the shop, a ; and the average. This one is different: " $0; exit }
  !($1 in average) { print "This line doesn'\''t start with the exact name of a shop: " $0; exit }
  seen[$1]++ { print $1 " is in ~/averages.txt more than once."; exit }
  $2 !~ /^[0-9]+\.[0-9][0-9]$/ { print "The average should be a number with exactly two decimals: " $0; exit }
  $2 - average[$1] > 0.011 || average[$1] - $2 > 0.011 {
    if ($2 - sum[$1] < 0.011 && sum[$1] - $2 < 0.011) print $2 " is everything " $1 " sold together. Divide it by the number of days."
    else print "The average of " $1 " isn'\''t " $2 ". There are " days[$1] " days for this shop in the file."
    exit
  }' "$wanted" "$EXPECTED/sales.csv" "$file")
[ -z "$problem" ] || fail "$problem"
found=$(grep -c . "$file")
[ "$found" = 6 ] || fail "~/averages.txt has $found of the 6 shops."
[ "$(cut -d ';' -f 1 "$file")" = "$(cut -d ';' -f 1 "$wanted")" ] || fail "All six averages are right. The lines should be sorted by the name of the shop."
fail "Almost: $(grep -vxFf "$wanted" "$file" | head -n 1) is off by a cent. Round the average to two decimals, only once and at the very end."
