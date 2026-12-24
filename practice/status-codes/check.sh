# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/status.txt wanted=$EXPECTED/status.txt
unchanged access.log || fail "~/access.log has changed. Press Reset to get it back, and save the result as ~/status.txt."
[ -e "$file" ] || fail "There is no ~/status.txt yet."
[ -f "$file" ] || fail "~/status.txt should be a file."
[ -s "$file" ] || fail "~/status.txt is empty. Was there an error message in the terminal?"

problem=$(awk '
  FNR == NR { count[$2] = $1; codes++; next }
  NF == 0 { print "~/status.txt has an empty line in it."; exit }
  $1 in count && $2 == count[$1] { print "Put the count first and the status code after it. This line has them the other way round: " $0; exit }
  NF != 2 || $1 !~ /^[0-9]+$/ { print "Each line should have a count and a status code. This one is different: " $0; exit }
  !($2 in count) { print $2 " isn'\''t the status code of any request in the log."; exit }
  seen[$2]++ { print "The status code " $2 " is in ~/status.txt more than once. All its requests belong together."; exit }
  $1 != count[$2] { print "The count for the status code " $2 " isn'\''t right: " $1 "."; exit }
  FNR > 1 && $1 + 0 > before + 0 && !order { order = "The most frequent code should be first, but " before " is listed above " $1 "." }
  { before = $1; found++ }
  END {
    if (found == codes) print order
    else if (found == FNR) print "~/status.txt has " found " of the " codes " different status codes."
  }' "$wanted" "$file")
[ -z "$problem" ] || fail "$problem"
pass "Seven different codes. Of the 572 requests, 11 ended in an error of the server."
