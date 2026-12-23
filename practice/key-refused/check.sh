# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
# try SERVER FILE: logs in the way "ssh SERVER" does; nobody is there to answer a question.
try() {
  out=$(as_learner timeout 12 ssh -o BatchMode=yes "$1" "cat $2" 2> /run/learnbash/ssh.err)
  status=$?
  err=$(</run/learnbash/ssh.err)
}

try web01 version.txt
[[ $err == *"are too open"* ]] && fail "ssh web01 still ignores your key, and says that its permissions are too open."
if [ "$status" != 0 ]; then
  [[ $err != *"Permission denied"* ]] || fail "The key can be used now, but the server still says no: ${err##*$'\n'}"
  fail "ssh web01 still doesn't get in${err:+: ${err##*$'\n'}}"
fi
[ "$out" = "$(cat /home/deploy/version.txt)" ] || fail "ssh web01 cat version.txt gets in, but prints: ${out:-nothing}"

try backup01 last.txt
[ "$status" = 0 ] || fail "ssh web01 works. But now ssh backup01 fails: ${err##*$'\n'}"
[ "$out" = "$(cat /home/backup/last.txt)" ] || fail "ssh web01 works. But ssh backup01 cat last.txt prints: ${out:-nothing}"
pass "Both servers let you in, without a question."
