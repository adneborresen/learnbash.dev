# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/times.txt
[ -e "$file" ] || fail "There is no ~/times.txt yet."
[ -f "$file" ] || fail "~/times.txt should be a file."
[ -s "$file" ] || fail "~/times.txt is still empty."
grep -q '2027-04-0[34]' "$file" && fail "April is in ~/times.txt. The work is on the fourth of March, but 04/03/2027 was read as the third of April."

mapfile -t lines < "$file"
wanted=("UTC: Thursday 2027-03-04 21:30" "Tokyo: Friday 2027-03-05 06:30" "New York: Thursday 2027-03-04 16:30")
for i in 0 1 2; do
  want=${wanted[i]} place=${wanted[i]%%:*} line=${lines[i]-}
  [ "$line" = "$want" ] && continue
  if [ -z "$line" ]; then
    grep -qxF -- "$want" "$file" && fail "The line for $place is right, but it should be line $((i + 1)), without empty lines."
    fail "Line $((i + 1)) of ~/times.txt should be the one for $place. It is still missing."
  fi
  [[ $line == "$place:"* ]] || fail "Line $((i + 1)) should be the one for $place and begin with \"$place: \". It is: $line"
  [[ $line =~ ^"$place: "[A-Z][a-z]+day\ 2027-[0-9]{2}-[0-9]{2}\ [0-9]{2}:[0-9]{2}$ ]] ||
    fail "The line for $place should have the same form as the one for UTC: weekday, year-month-day, hours:minutes. It is: $line"
  if [[ $line == *21:30 ]]; then
    fail "By the clock in $place it isn't 21:30 then. That is the time in UTC. Did date know that? The line is: $line"
  fi
  fail "This isn't the moment when the work starts: $line"
done
[ "${#lines[@]}" = 3 ] || fail "The three lines are right, but something comes after them: ${lines[3]:-an empty line}"
pass "Friday morning in Tokyo, Thursday afternoon in New York. Now everybody knows when to put the kettle on."
