# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script merge.sh executable

# The test files go to the script through $stdin: first file, a line with only "--", second file.
# Neither ends with a newline.
first='# The settings of the shop

port=8080
port_ssl=8443
#debug=on
name=Tea & mugs
url=http://localhost/?lang=en&page=1
  # not a setting, just a line

path=C:\old\new
root=/srv/www
root_cache=no
title=Shop
motto='
second='# only for the test machine
debug=off

url=http://test/?lang=de&page=2
port=9090
title=
path=D:\temp\n & more/things
#name=nothing
root.cache=/tmp/cache
motto=tea = life
extra=last'
# shellcheck disable=SC2016 # runs in the copy of the home folder
stdin="$first
--
$second" prepare='text=$(cat)
  mkdir -p "test files"
  printf "%s" "${text%%?--?*}" > "test files/first.conf"; printf "%s" "${text#*?--?}" > second.conf
  cp "test files/first.conf" .first; cp second.conf .second; : > nothing.conf
  n=0
  try() { n=$((n + 1)); ./merge.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try "test files/first.conf" second.conf
  cmp -s "test files/first.conf" .first && cmp -s second.conf .second || touch .changed
  try "test files/first.conf" nothing.conf
  try "test files/first.conf" missing.conf' seconds=20 run_script merge.sh second.conf
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

load 1
want='# The settings of the shop

port=9090
port_ssl=8443
#debug=on
name=Tea & mugs
url=http://test/?lang=de&page=2
  # not a setting, just a line

path=D:\temp\n & more/things
root=/srv/www
root_cache=no
title=
motto=tea = life
debug=off
root.cache=/tmp/cache
extra=last'
[ -n "$out" ] || fail "The script prints nothing.${err:+  On the error output: ${err%%$'\n'*}}"
setting() { awk -v start="$1=" 'index($0, start) == 1 { print; exit }'; } # setting NAME: its line
mapfile -t lines <<<"$out"
mapfile -t wanted <<<"$want"
if [ "$out" != "$want" ]; then
  # The most telling difference first: a setting with a wrong value, then a missing or extra line, then the order.
  for line in "${wanted[@]}"; do
    [ -n "$line" ] || continue
    grep -qxF -- "$line" <<<"$out" && continue
    name=${line%%=*}
    was=$(setting "$name" <<<"$first") new=$(setting "$name" <<<"$second") got=$(setting "$name" <<<"$out")
    if [ -n "$got" ] && [ "$got" = "$was" ] && [ -n "$new" ]; then
      fail "The second file has \"$new\", but the result still has the value of the first file: $got"
    fi
    fail "This line should be in the result: $line  ${got:+There is this one instead: }${got:-It is missing.}"
  done
  for line in "${lines[@]}"; do
    [ -z "$line" ] || grep -qxF -- "$line" <<<"$want" || fail "This line shouldn't be in the result: $line"
  done
  twice=$(grep . <<<"$out" | sort | uniq -d | head -n 1)
  [ -z "$twice" ] || fail "This line is in the result more than once: $twice"
  for i in "${!wanted[@]}"; do
    [ "${lines[i]-}" = "${wanted[i]}" ] || fail "All settings are there, but not in the right places: line $((i + 1)) should be: ${wanted[i]:-(empty)}  It is: ${lines[i]:-(empty)}"
  done
  fail "The right lines are there, but then more follow. The result should have ${#wanted[@]} lines. It has ${#lines[@]}."
fi
[ "$status" = 0 ] || fail "The result is right, but the exit status is $status instead of 0."
[ ! -e "$sandbox/.changed" ] || fail "The result is right, but one of the two files has changed. Both should stay as they are."
load 2
[ "$out" = "$first" ] || fail "If the second file is empty, the result should be the first file, line by line. It has $(grep -c '' <<<"$out") lines instead of $(grep -c '' <<<"$first"), or other ones."
[ "$status" = 0 ] || fail "If the second file is empty, the result is right, but the exit status is $status instead of 0."

refuses() { # refuses HOW STATUS OUT ERR
  [ -z "$3" ] || fail "$1, nothing should come out on the normal output. This did: ${3%%$'\n'*}"
  [ -n "$4" ] || fail "$1, the script says nothing. There should be a message on the error output."
  [ "$2" = 1 ] || fail "$1, the exit status should be 1. It was $2."
}
load 3; refuses "If the second file doesn't exist" "$status" "$out" "$err"
refuses "With only one file on the command line" "$none" "$none_out" "$none_err"
pass "The second file wins, and every comment is still where it was."
