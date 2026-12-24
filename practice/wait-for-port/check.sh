# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script wait-for-port.sh executable

# Port 18473: an SSH server that is up all the time. Port 8473: nothing.
# Port 8474: a web server that comes up after two seconds.
dropbear -p 127.0.0.1:18473 -P /run/learnbash/ssh.pid -r /etc/dropbear/dropbear_ed25519_host_key 2> /dev/null
trap 'kill "$(cat /run/learnbash/ssh.pid)" 2> /dev/null; pkill -f 127.0.0.1:8474' EXIT

# One run for all cases. Case N leaves its output in .N.out, .N.err and .N.status, and its time in .N.ms.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='n=0
  try() {
    local from to
    n=$((n + 1)) from=${EPOCHREALTIME/./}
    ./wait-for-port.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"
    to=${EPOCHREALTIME/./}
    echo $(((to - from) / 1000)) > ".$n.ms"
  }
  try 18473 6
  try 8473 2
  mkdir -p web
  (sleep 2; exec busybox-extras httpd -f -p 127.0.0.1:8474 -h web) > /dev/null 2>&1 &
  try 8474 8
  kill $!' seconds=25 run_script wait-for-port.sh 8473
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status") ms=$(< "$sandbox/.$1.ms"); }

up() { # up HOW PORT
  [ "$out" = "Port $2 is up." ] ||
    fail "$1, the script should print: Port $2 is up.  It printed: ${out:-nothing}${err:+  On the error output: ${err%%$'\n'*}}"
  [ -z "$err" ] || fail "$1, the script reports that the port is up. But this comes out on the error output as well: ${err%%$'\n'*}"
  [ "$status" = 0 ] || fail "$1, the script says so, but ends with exit status $status instead of 0."
}
load 1
up "If an SSH server is running on port 18473" 18473
((ms < 5500)) || fail "The port was open from the start, but the script took $((ms / 1000)) seconds, as long as the limit. It should end as soon as the port answers."
load 2
first=${err%%$'\n'*}
want="Port 8473 is still down after 2 seconds."
[ -z "$out" ] || fail "Nothing is running on port 8473 (only on 18473). Nothing should come out on the normal output, but the script printed: ${out%%$'\n'*}"
[ "$err" = "$want" ] || fail "Nothing is running on port 8473, and the limit is 2 seconds. The error output should only say: $want  It ${first:+begins with: }${first:-is empty.}"
[ "$status" = 1 ] || fail "If the port is still down at the end, the exit status should be 1. It was $status."
((ms >= 900)) || fail "Nothing is running on port 8473, and the limit is 2 seconds. But the script gave up after $ms milliseconds."
((ms < 9000)) || fail "With a limit of 2 seconds, the script took $((ms / 1000)) seconds to give up."
load 3
up "If a web server on port 8474 needs 2 seconds to start, and the limit is 8 seconds" 8474
((ms < 7500)) || fail "The web server on port 8474 was there after 2 seconds, but the script waited for $((ms / 1000)). It should end as soon as the port answers."

[ -z "$none_out" ] || fail "If an argument is missing, nothing should come out on the normal output. This did: ${none_out%%$'\n'*}"
[ -n "$none_err" ] || fail "If an argument is missing, the script says nothing. There should be a message on the error output."
[ "$none" = 2 ] || fail "If an argument is missing, the exit status should be 2. It was $none."
pass "Not a second too long, and never forever."
