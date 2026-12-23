# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged backup.sh || fail "~/backup.sh has changed. It was fine as it was: press Reset to get it back."
list=$(crontab -u learner -l 2> /dev/null) || fail "Your list of jobs is empty now: crontab -l shows nothing. Even the job of 7:15 is gone. Press Reset to get it back."

# The lines that start the backup, each with the times it would run: "good", or a description.
mapfile -t jobs < <(awk '
  # How many values from lo to hi does the field allow? The last one is left in "value".
  function count(field, lo, hi,   part, n, i, step, from, to, range, hit, found) {
    if (tolower(field) ~ /^(jan-dec|mon-sun|sun-sat)$/) field = "*"
    n = split(field, part, ",")
    for (i = 1; i <= n; i++) {
      if (part[i] !~ /^(\*|[0-9]+(-[0-9]+)?)(\/[0-9]+)?$/) return -1
      step = 1
      if (split(part[i], range, "/") == 2) step = range[2] + 0
      if (step < 1) return -1
      from = lo; to = hi
      if (range[1] != "*") { split(range[1] "-" range[1], hit, "-"); from = hit[1] + 0; to = hit[2] + 0 }
      for (; from <= to; from += step) found[hi == 7 ? from % 7 : from] = 1
    }
    n = 0
    for (i in found) { n++; value = i + 0 }
    return n
  }
  /^[[:space:]]*(#|$)/ || !/backup/ { next }
  /^[[:space:]]*@/ { print ($1 ~ /^@(daily|midnight)$/ ? "at midnight, not at three" : "with " $1 ", not at three") ".\t"; next }
  /^[[:space:]]*[A-Za-z_]+[[:space:]]*=/ { next }
  {
    minutes = count($1, 0, 59); minute = value
    hours = count($2, 0, 23); hour = value
    days = count($3, 1, 31) == 31 && count($4, 1, 12) == 12 && count($5, 0, 7) == 7
    if (minutes == 1 && hours == 1 && minute == 0 && hour == 3) when = days ? "good" : "at 3:00, but not every night. The last three fields, for the days, all need a *."
    else if (minutes == 1 && hours == 1 && minute == 0 && hour == 15) when = "at 15:00, in the afternoon. The hours go from 0 to 23."
    else if (minutes == 1 && hours == 1) when = sprintf("at %d:%02d. The minute comes first, then the hour.", hour, minute)
    else if (hours == 1 && hour == 3) when = minutes " times each night, between 3:00 and 3:59. Which minute do you want?"
    else when = "more than once a night. Both the minute and the hour need a number."
    command = $0
    sub(/^[[:space:]]*([^[:space:]]+[[:space:]]+){5}/, "", command)
    print when "\t" command
  }' <<< "$list")
[ "${#jobs[@]}" -gt 0 ] || fail "There is no job for the backup in your list yet: crontab -l shows no line with backup.sh."
for job in "${jobs[@]}"; do
  when=${job%%$'\t'*}
  [ "$when" = good ] || fail "The backup is in your list, but it would run $when"
done
[ "${#jobs[@]}" = 1 ] || fail "The backup is in your list ${#jobs[@]} times. Once a night is enough."
grep -qE '^[[:space:]]*15[[:space:]]+7[[:space:]]+\*[[:space:]]+\*[[:space:]]+1-5[[:space:]]+/home/learner/bin/open-orders\.sh[[:space:]]*$' <<< "$list" ||
  fail "The new job is right. But the old one, which prints the open orders at 7:15 on weekdays, is gone or changed."

# Starts the job like cron does, in a copy of the home folder.
# (A % that isn't written \% ends the command.)
command=${jobs[0]#*$'\t'}
command=${command//'\%'/$'\1'}
command=${command%%\%*}
command=${command//$'\1'/%}
# shellcheck disable=SC2016 # runs in the copy
prepare='rm -f backups/*
cat > .as-cron.sh <<"END"
exec env -i HOME=/home/learner LOGNAME=learner USER=learner PATH=/bin:/usr/bin:/sbin:/usr/sbin SHELL=/bin/sh /bin/sh -c "$1"
END' seconds=12 run_script .as-cron.sh "$command"
archives=("$sandbox"/backups/*.tar.gz)
problem=${err%%$'\n'*}
[ -s "${archives[0]}" ] || fail "At three the job starts, but there is no backup afterwards.${problem:+ It says: $problem}"
pass "Every night at three, whether Femi thinks of it or not."
