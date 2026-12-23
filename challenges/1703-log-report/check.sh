# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script log-report.sh executable

# One run for all calls, with a log of the check's own in a file with a space in its name.
#   All days: stock 12 errors, api 9, returns 9, label-printer 5, gift-cards 1 = 36 of 60 lines
#   2027-03-02: stock 7, returns 2, label-printer 2, api 1, gift-cards 1 = 13 of 21 lines
#   2027-03-03: no errors, 6 lines
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='add() { local i; for ((i = 0; i < $1; i++)); do echo "$2"; done; } # add TIMES LINE
  {
    add 5 "2027-03-01 08:00:01 ERROR stock Lost count"; add 8 "2027-03-01 09:10:00 ERROR api Too slow"
    add 6 "2027-03-01 09:20:00 INFO api Answered"; add 7 "2027-03-01 10:00:00 ERROR returns Parcel unknown"
    add 3 "2027-03-01 10:05:00 ERROR label-printer Out of paper"
    add 4 "2027-03-01 11:00:00 WARN stock Next count on 2027-03-02 or an ERROR follows"
    add 3 "2027-03-02 08:00:01 INFO api Last ERROR was yesterday"; add 7 "2027-03-02 08:00:09 ERROR stock Lost count"
    add 1 "2027-03-02 09:00:00 ERROR gift-cards Expired"; add 2 "2027-03-02 09:30:00 ERROR returns Parcel unknown"
    add 5 "2027-03-02 10:00:00 INFO login Welcome"; add 2 "2027-03-02 10:30:00 ERROR label-printer Out of paper"
    add 1 "2027-03-02 11:00:00 ERROR api Too slow"
    add 6 "2027-03-03 08:00:00 INFO login Welcome after the ERROR"
  } > "till and web.log"
  n=0
  try() { ./log-report.sh "$@" > .$n.out 2> .$n.err; echo $? > .$n.status; n=$((n + 1)); }
  try "till and web.log"; try -n 10 "till and web.log"; try -d 2027-03-02 -n 4 "till and web.log"
  try -n 2 -d 2027-03-03 "till and web.log"; try february.log; try -n two "till and web.log"; try -n 0 "till and web.log"
  try -x "till and web.log"' \
  seconds=25 run_script log-report.sh
printf '%s' "$out" > "$sandbox/.8.out"
printf '%s' "$err" > "$sandbox/.8.err"
echo "$status" > "$sandbox/.8.status"

load() { # load N: the results of that call
  out=$(<"$sandbox/.$1.out") err=$(<"$sandbox/.$1.err") status=$(<"$sandbox/.$1.status")
  complaint=${err%%$'\n'*}
  complaint=${complaint:+  On the error output: ${complaint#*log-report.sh: }}
}

# reports N CALL LINE...: that call prints exactly these lines.
reports() {
  local call=$2 got a b i=0 want where
  load "$1"
  shift 2
  mapfile -t got <<<"$out"
  for want in "$@"; do
    where="$call: line $((i + 1)) of the report"
    if [ "${got[i]-}" != "$want" ]; then
      read -r -a a <<<"$want"
      read -r -a b <<<"${got[i]-}"
      [ "${a[*]}" != "${b[*]}" ] || fail "$where has the right text, but not the right spaces. With a · for each space, it should be: ${want// /·}  It is: ${got[i]// /·}"
      fail "$where should be: ${a[*]}  It is: ${b[*]:-empty}$complaint"
    fi
    i=$((i + 1))
  done
  [ -z "${got[i]-}" ] || fail "$call: the report should have $# lines. After them comes: ${got[i]}"
  [ -z "$err" ] || fail "$call: the report is right, but there is an error message.$complaint"
  [ "$status" = 0 ] || fail "$call: the report is right, but the exit status is $status. It should be 0."
}
reports 0 './log-report.sh "till and web.log"' "Errors: 36 of 60 lines" \
  "stock               12  33.3%" "api                  9  25.0%" "returns              9  25.0%"
reports 1 './log-report.sh -n 10 "till and web.log", with errors in only five parts' "Errors: 36 of 60 lines" \
  "stock               12  33.3%" "api                  9  25.0%" "returns              9  25.0%" "label-printer        5  13.9%" "gift-cards           1   2.8%"
reports 2 './log-report.sh -d 2027-03-02 -n 4 "till and web.log"' "Errors: 13 of 21 lines" \
  "stock                7  53.8%" "label-printer        2  15.4%" "returns              2  15.4%" "api                  1   7.7%"
reports 3 './log-report.sh -n 2 -d 2027-03-03 "till and web.log", a day without errors' "Errors: 0 of 6 lines"

# refuses N CALL STATUS WHY
refuses() {
  load "$1"
  [ -z "$out" ] || fail "$4, but $2 prints on the normal output: ${out%%$'\n'*}"
  if [ "$3" = 2 ]; then
    [[ $err == *[Uu]sage:*"log-report.sh [-d DAY] [-n NUMBER] FILE"* ]] || fail "$4, so $2 should print on the error output: Usage: ./log-report.sh [-d DAY] [-n NUMBER] FILE  It printed: ${err:-nothing}"
  else
    [[ $err == *february.log* ]] || fail "$4, so $2 should print a message with its name on the error output. It printed: ${err:-nothing}"
  fi
  [ "$status" = "$3" ] || fail "$4. $2 says so, but the exit status is $status. It should be $3."
}
refuses 4 "./log-report.sh february.log" 1 "There is no file february.log"
refuses 5 './log-report.sh -n two "till and web.log"' 2 "\"two\" isn't a whole number"
refuses 6 './log-report.sh -n 0 "till and web.log"' 2 "The number of parts is 1 or more"
refuses 7 './log-report.sh -x "till and web.log"' 2 "There is no option -x"
refuses 8 "./log-report.sh" 2 "Without a file there is nothing to report on"
pass "Numbers instead of the loudest voice: Tendai knows where to start."
