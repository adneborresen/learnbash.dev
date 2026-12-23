# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
# 127.0.0.1:8140 is fine as well.
[[ $given =~ ^[0-9.]+:([0-9]+)$ ]] && export ANSWER=${BASH_REMATCH[1]}
given=$(number_answer) || fail "$given"
case $given in
  8140) pass "stock-api is listening on port 8140. The photos of the summer party go back to where they belong." ;;
  8014) fail "On 8014, photo-api is listening. The notice next to the screen is out of date." ;;
  8104) fail "On 8104, label-api is listening. Look at the last column again." ;;
  5432) fail "5432 is the port of the database. stock-api connects to it, but it doesn't wait there itself." ;;
esac
list=$(ss -Htnp)
grep -qE ":$given .*:5432 " <<< "$list" &&
  fail "From port $given, stock-api calls the database. That number is different each time, and nobody can connect to it. Where does it listen?"
grep -q "pid=$given," <<< "$list" && fail "$given is the number of the process, not of a port."
((given <= 65535)) || fail "$given can't be a port. The highest one is 65535."
fail "Nobody is listening on port $given."
