# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script disk-alarm.sh executable

full() { df --output=pcent "$1" | tail -n 1 | tr -dc 0-9; }
photos=$(full /srv/photos) backup=$(full /srv/backup)
# One run for all cases. Case N leaves its output in .N.out, .N.err and .N.status.
prepare="n=0
  try() { n=\$((n + 1)); ./disk-alarm.sh \"\$@\" > .\$n.out 2> .\$n.err; echo \$? > .\$n.status; }
  try $((photos - 1)) /srv/photos; try $photos /srv/photos; try 100 /srv/photos; try 9 /srv/backup
  try $((photos - 1)) /srv/photos/2026/11; try 80 /srv/fotos" seconds=20 run_script disk-alarm.sh 80
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

warns() { # warns CASE LIMIT FOLDER PERCENTAGE
  local how="./disk-alarm.sh $2 $3, which is $4% full,"
  load "$1"
  [ -z "$out" ] || fail "$how: nothing should come out on the normal output, the warning belongs on the error output. This came out: ${out%%$'\n'*}"
  [ -n "$err" ] || fail "$how should give a warning. The script said nothing."
  [[ $err == *"$3"* && $err =~ (^|[^0-9])$4([^0-9]|$) ]] ||
    fail "$how: the warning should contain the folder and the percentage. It says: ${err%%$'\n'*}"
  [ "$status" = 1 ] || fail "$how gives a warning, but ends with exit status $status. It should be 1."
}
silent() { # silent CASE LIMIT FOLDER PERCENTAGE
  local how="./disk-alarm.sh $2 $3, which is $4% full,"
  load "$1"
  [ -z "$out$err" ] || fail "$how should say nothing. It said: ${err:-$out}"
  [ "$status" = 0 ] || fail "$how says nothing, but ends with exit status $status. It should be 0."
}
refuses() { # refuses HOW STATUS OUT ERR
  [ -z "$3" ] || fail "$1, nothing should come out on the normal output. This did: ${3%%$'\n'*}"
  [ -n "$4" ] || fail "$1, the script says nothing. There should be a message on the error output."
  [ "$2" = 2 ] || fail "$1, the exit status should be 2. It was $2."
}
warns 1 $((photos - 1)) /srv/photos "$photos"
silent 2 "$photos" /srv/photos "$photos"
silent 3 100 /srv/photos "$photos"
warns 4 9 /srv/backup "$backup"
warns 5 $((photos - 1)) /srv/photos/2026/11 "$photos"
load 6
refuses "If the folder doesn't exist" "$status" "$out" "$err"
refuses "Without a folder" "$none" "$none_out" "$none_err"

# ---------------------------------------------------------------- cron
mapfile -t jobs < <(crontab -u learner -l 2> /dev/null | grep -vE '^[[:space:]]*(#|$)' | grep disk-alarm)
[ ${#jobs[@]} -gt 0 ] || fail "The script does its job. Now cron has to run it: there is no line with disk-alarm.sh in your crontab yet."
[ ${#jobs[@]} = 1 ] || fail "There are ${#jobs[@]} lines with disk-alarm.sh in your crontab. One is enough."
read -r minute hour day month weekday command <<<"${jobs[0]}"
[ -n "$command" ] || fail "A line in the crontab needs five fields for the time, then the command. This one is too short: ${jobs[0]}"

# values FIELD LOWEST HIGHEST: what a field for the time stands for, one number per line.
values() {
  local part step from to parts
  IFS=, read -r -a parts <<<"$1"
  for part in "${parts[@]}"; do
    step=1
    [[ $part != */* ]] || { step=${part#*/} part=${part%%/*}; }
    case $part in
      '*') from=$2 to=$3 ;;
      *-*) from=${part%-*} to=${part#*-} ;;
      *) from=$part to=$part ;;
    esac
    [[ "$step $from $to" =~ ^[0-9]+\ [0-9]+\ [0-9]+$ ]] && ((10#$step > 0)) || return
    for ((m = 10#$from; m <= 10#$to; m += 10#$step)); do echo "$m"; done
  done | sort -nu
}
always() { [ "$1" = '*' ] || [ "$(values "$@" | wc -l)" -gt $(($3 - $2)) ]; }
mapfile -t at < <(values "$minute" 0 59)
regular=no
if [ ${#at[@]} = 4 ] && ((at[1] - at[0] == 15 && at[2] - at[1] == 15 && at[3] - at[2] == 15)); then regular=yes; fi
if [ $regular = no ] || ! always "$hour" 0 23 || ! always "$day" 1 31 || ! always "$month" 1 12 || ! always "$weekday" 0 6; then
  fail "This line in your crontab doesn't run the script every 15 minutes, day and night: ${jobs[0]}"
fi
# As cron would run it: from the home folder, with hardly any variables.
said=$(as_learner env -i HOME=/home/learner LOGNAME=learner SHELL=/bin/sh PATH=/usr/bin:/bin timeout 10 /bin/sh -c "$command" 2>&1)
status=$?
[[ $said == */srv/photos* && $said == *"$photos"* ]] ||
  fail "/srv/photos is $photos% full, but if cron runs this command, there is no warning: $command  It says: ${said:-nothing}"
((photos > 80)) && [ "$status" != 1 ] && fail "The command in your crontab should end with the exit status of the script. It ends with $status."
arguments=${command#*disk-alarm.sh}
[[ $arguments =~ (^|[^0-9])80([^0-9]|$) ]] || fail "The limit in your crontab should be 80. The command is: $command"
pass "It warns above the limit, keeps quiet below it, and cron asks every 15 minutes."
