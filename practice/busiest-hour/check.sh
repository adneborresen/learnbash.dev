# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the hour into the answer box first."
# "9", "09:00", "09:00-10:00" and "09:00 to 09:59" mean the same hour.
[[ $given =~ ^([0-9]{1,2})(:00(:00)?)?( *(-|to) *(10(:00(:00)?)?|0?9:59(:59)?))?$ ]] || fail "Enter just the hour, as two digits: from 00 to 23."
hour=$((10#${BASH_REMATCH[1]}))
[ "$hour" = 9 ] && pass "Hour 09 it is, with 96 requests."
[ "$hour" -le 23 ] || fail "Enter the hour of the day, from 00 to 23. $given looks like a count."
printf -v hour %02d "$hour"
count=$(grep -cF "[14/Dec/2026:$hour:" "$LEARNER_HOME/access.log")
[ "$hour" = 14 ] && fail "Close: hour 14 has $count requests, but another has more. Do you count all the visitors, whatever their address looks like?"
fail "Hour $hour has $count requests. Another hour has more."
