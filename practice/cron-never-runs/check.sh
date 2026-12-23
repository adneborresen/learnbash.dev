# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
day=$(date -d yesterday +%F)

# Reads the crontab the way cron does: settings for the environment, then jobs.
settings=() jobs=() elsewhen=""
while IFS= read -r line; do
  if [[ $line =~ ^[[:space:]]*(#|$) ]]; then
    continue
  elif [[ $line =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=[[:space:]]*(.*)$ ]]; then
    name=${BASH_REMATCH[1]} value=${BASH_REMATCH[2]}
    [[ $value =~ ^\"(.*)\"[[:space:]]*$ || $value =~ ^\'(.*)\'[[:space:]]*$ ]] && value=${BASH_REMATCH[1]}
    settings+=("$name=$value")
  elif [[ $line =~ ^[[:space:]]*0?30[[:space:]]+0?2[[:space:]]+(\*|1-31|\*/1)[[:space:]]+(\*|1-12|\*/1)[[:space:]]+(\*|0-6|0-7|1-7|\*/1)[[:space:]]+(.+)$ ]]; then
    jobs+=("${BASH_REMATCH[4]}")
  elif [[ $line == *daily-sales* || $line == *sum-sales* ]]; then
    elsewhen=$line
  fi
done < <(crontab -u learner -l 2> /dev/null)
[ "${#jobs[@]}" -gt 0 ] || fail "Nothing in the crontab runs every night at 02:30.${elsewhen:+ This line runs at another time: $elsewhen}"
[ -z "$elsewhen" ] || fail "The job should run once a night, at 02:30. There is still another line in the crontab: $elsewhen"

# Runs the jobs of 02:30 in a copy of the home folder, with nothing but cron's own environment.
# (A % that isn't written \% ends the command.)
# shellcheck disable=SC2016 # runs in the copy
prepare='rm -f "shop/reports/$(date -d yesterday +%F).txt"; : > shop/daily-sales.log
cat > .as-cron.sh <<"END"
job=$1; shift
exec env -i HOME=/home/learner LOGNAME=learner USER=learner PATH=/bin:/usr/bin:/sbin:/usr/sbin SHELL=/bin/sh "$@" /bin/sh -c "cd \"\$HOME\" && exec \"\$SHELL\" -c \"\$0\"" "$job"
END'
again=()
for job in "${jobs[@]}"; do
  job=${job//'\%'/$'\1'}
  job=${job%%\%*}
  job=${job//$'\1'/%}
  seconds=12 run_script "${again[@]}" .as-cron.sh "$job" "${settings[@]}"
  again=(--again)
  # shellcheck disable=SC2034 # used by run_script
  prepare=
  report=$sandbox/shop/reports/$day.txt
  cmp -s "$report" "$EXPECTED/report.txt" && break
done
problem=$({ cat "$sandbox/shop/daily-sales.log"; echo "$err"; echo "$out"; } 2> /dev/null | grep -m 1 .)
problem=${problem##*daily-sales.sh: }
[ -e "$report" ] || fail "Started by cron, the job still writes no report.${problem:+ It says: $problem}"
[ -s "$report" ] || fail "Started by cron, the job writes an empty report.${problem:+ It says: $problem}"
cmp -s "$report" "$EXPECTED/report.txt" || fail "Started by cron, the job writes a report, but it isn't complete.${problem:+ It says: $problem}"
pass "The report of tonight will be there in the morning, whoever starts the job."
