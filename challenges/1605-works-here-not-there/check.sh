# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
[ -f "$LEARNER_HOME/shelf/prices.csv" ] || fail "~/shelf/prices.csv is gone. Press Reset to get it back."

# Reads the crontab the way cron does: settings for the environment, then jobs.
settings=() jobs=() elsewhen=""
every='(\*|\*/1)[[:space:]]+'
while IFS= read -r line; do
  if [[ $line =~ ^[[:space:]]*(#|$) ]]; then
    continue
  elif [[ $line =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=[[:space:]]*(.*)$ ]]; then
    name=${BASH_REMATCH[1]} value=${BASH_REMATCH[2]}
    [[ $value =~ ^\"(.*)\"[[:space:]]*$ || $value =~ ^\'(.*)\'[[:space:]]*$ ]] && value=${BASH_REMATCH[1]}
    settings+=("$name=$value")
  elif [[ $line =~ ^[[:space:]]*0?0[[:space:]]+0?6[[:space:]]+$every$every(\*|0-6|0-7|1-7)[[:space:]]+(.+)$ ]]; then
    jobs+=("${BASH_REMATCH[4]}")
  else
    elsewhen=$line
  fi
done < <(crontab -u learner -l 2> /dev/null)
[ -z "$elsewhen" ] || fail "There is a job in your crontab that doesn't run every day at 6:00: $elsewhen"
[ "${#jobs[@]}" -gt 0 ] || fail "Nothing in your crontab runs every day at 6:00 any more."
[ "${#jobs[@]}" = 1 ] || fail "There are ${#jobs[@]} jobs at 6:00 in your crontab now. One is enough."

# Starts the job with nothing but cron's own environment. (A % that isn't written \% ends the command.)
job=${jobs[0]//'\%'/$'\1'}
job=${job%%\%*}
job=${job//$'\1'/%}
# shellcheck disable=SC2016 # runs in the copy
as_cron='cat > .as-cron.sh <<"END"
job=$1; shift
cd
exec env -i HOME=/home/learner LOGNAME=learner USER=learner PATH=/bin:/usr/bin:/sbin:/usr/sbin SHELL=/bin/sh "$@" /bin/sh -c '\''exec "$SHELL" -c "$1"'\'' sh "$job"
END'

# morning CODE: starts the job after a change to the files. Afterwards $log is the log, and $lost the first
# line that the job printed without adding it there. (What tee shows and writes to the log is fine.)
morning() {
  prepare="$as_cron
$1" seconds=10 run_script .as-cron.sh "$job" "${settings[@]}"
  log=$(cat "$sandbox/shelf/job.log" 2> /dev/null)
  lost=$(printf '%s\n%s\n' "$err" "$out" | grep -v '^$' | grep -m 1 -vxFf <(printf '%s\n' "$log"))
}

# A good morning, with new prices.
morning "rm -f shelf/list.txt list.txt
printf 'garden bench,100.00\nbird house,20.00\nrain barrel,40.00\n' > shelf/prices.csv
echo 'a line of yesterday' > shelf/job.log"
list=$(cat "$sandbox/shelf/list.txt" 2> /dev/null)
problem=$(printf '%s\n%s\n%s\n' "${log#a line of yesterday}" "$err" "$out" | grep -m 1 -iE 'not found|cannot|no such|denied|error')
[ "$list" = "$(printf '%-20s %7.2f EUR\n' "garden bench" 117 "bird house" 23.4 "rain barrel" 46.8)" ] ||
  fail "Started by cron, the job doesn't write the right ~/shelf/list.txt.${problem:+ It says: ${problem##*/make-list.sh: }}"

[[ $log == "a line of yesterday"* ]] || fail "The list is right, and there is a log. But every run replaces it: what yesterday's run had to say is gone."
[ -z "$lost" ] || fail "The list is right now, also in cron. But what the job prints isn't added to ~/shelf/job.log: $lost"

# A bad morning.
morning "rm -f shelf/prices.csv shelf/job.log"
[ -z "$lost" ] || fail "On a morning without prices.csv, this message isn't in ~/shelf/job.log, and nobody would see it: $lost"
[ -n "$log" ] || [ ! -s "$sandbox/job.log" ] || fail "The job has a log now, but cron starts in your home folder: it ends up in ~/job.log, not in ~/shelf/job.log."
[ -n "$log" ] || fail "On a morning without prices.csv there is no new list, and ~/shelf/job.log doesn't say a word about it."
pass "Tomorrow at six, the list will be ready. And if not, the log knows why."
