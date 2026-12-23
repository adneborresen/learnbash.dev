# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script users.sh executable

# One run for all cases. Case N leaves its output in .N.out, .N.err and .N.status.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='mkdir -p "from servers"
  printf "%s\n" root:x:0:0:root:/root:/bin/bash daemon:x:1:1::/usr/sbin:/usr/sbin/nologin \
    robot:x:999:999:Backup:/var/backups:/bin/bash zoe:x:10001:100:Zoe:/home/zoe:/opt/nologin-tools/zsh \
    ada:x:1002:100:"Ada Lovelace,,,":/home/ada:/bin/bash min:x:1000:100::/home/min: \
    www:x:1500:1500:Website:/srv/www:/usr/sbin/nologin old:x:2000:2000::/opt/old:/bin/false gone:x:2001:2001::/home/gone:/sbin/nologin \
    nologin-fan:x:1010:100:Test:/home/fan:/bin/bash ben:x:1011:100:"shell was /bin/false before":/home/ben:/usr/bin/fish \
    nobody:x:65534:65534:nobody:/:/usr/sbin/nologin > "from servers/web 1.passwd"
  printf "noor:x:1020:100:Noor:/home/noor:/bin/sh" >> "from servers/web 1.passwd"
  n=0
  try() { n=$((n + 1)); ./users.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try "from servers/web 1.passwd"; try' seconds=20 run_script users.sh no-such-file
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }
load 1
[ -n "$out" ] || fail "For a file with six people in it, the script prints nothing.${err:+  On the error output: ${err%%$'\n'*}}"
people=("min 1000 /home/min" "ada 1002 /home/ada" "nologin-fan 1010 /home/fan" "ben 1011 /home/ben" "noor 1020 /home/noor" "zoe 10001 /home/zoe")
declare -A why=(
  [min]="An empty last field means the standard shell."
  [nologin-fan]="The word nologin is only part of the name."
  [zoe]="The program is called zsh. Only its folder has nologin in the name."
  [ben]="Only the shell counts, not the comment."
  [noor]="It is the last line of the file, and it doesn't end with a newline."
  [root]="The id is below 1000."
  [robot]="The id, 999, is below 1000."
  [old]="The shell is /bin/false."
  [gone]="The shell is /sbin/nologin."
  [www]="The shell is /usr/sbin/nologin."
)
mapfile -t lines <<<"$out"
clean=()
for line in "${lines[@]}"; do
  read -r name id home rest <<<"$line"
  clean+=("$name $id $home${rest:+ $rest}")
done
all=$(printf '%s\n' "${clean[@]}")
for person in "${people[@]}"; do
  name=${person%% *}
  grep -qxF -- "$person" <<<"$all" && continue
  found=$(grep -m 1 -- "^$name " <<<"$all") && fail "There should be a line: $person  The script printed: $found"
  fail "$name is missing. This line should be there: $person${why[$name]+  ${why[$name]}}"
done
for line in "${clean[@]}"; do
  name=${line%% *}
  printf '%s\n' "${people[@]}" | grep -qxF -- "$line" || fail "This line shouldn't be there: $line${why[$name]+  ${why[$name]}}"
done
[ ${#clean[@]} = ${#people[@]} ] || fail "Every person should have exactly one line. There are ${#clean[@]} lines for ${#people[@]} people."
[ "$all" = "$(printf '%s\n' "${people[@]}")" ] || fail "All the right people, but not in the order of their ids: $(printf '%s\n' "${clean[@]}" | cut -d ' ' -f 2 | paste -s -d ' ')"
[ "$status" = 0 ] || fail "The list is right, but the exit status is $status instead of 0."

load 2
read -r name id home rest <<<"$out"
[ "$name $id $home$rest" = "learner 1000 /home/learner" ] ||
  fail "Without a file, the script should look at /etc/passwd, where you are the only person: learner 1000 /home/learner  It printed: ${out:-nothing}${err:+  On the error output: ${err%%$'\n'*}}"

[ -z "$none_out" ] || fail "If the file doesn't exist, nothing should come out on the normal output. This did: ${none_out%%$'\n'*}"
[ -n "$none_err" ] || fail "If the file doesn't exist, the script says nothing. There should be a message on the error output."
[ "$none" = 1 ] || fail "If the file doesn't exist, the exit status should be 1. It was $none."
pass "Everybody who can log in, and nobody else."
