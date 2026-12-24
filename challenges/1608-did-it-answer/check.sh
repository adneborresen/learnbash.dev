# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script site-ok.sh executable

# All visits in one run: starting curl is slow enough. Number N leaves its output in .N.out and its
# exit status in .N.status.
visits=(cgi-bin/checkout "" summer-sale cgi-bin/search)
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='n=0
  for page in cgi-bin/checkout "" summer-sale cgi-bin/search; do
    ./site-ok.sh "http://shop.test/$page" > ".$n.out" 2> /dev/null < /dev/null
    echo $? > ".$n.status"
    n=$((n + 1))
  done' seconds=20 run_script site-ok.sh http://shop.test:81/
nobody_out=$out nobody_status=$status

# compare URL WHAT LINE STATUS: with $out and $status
compare() {
  if [ "$out" = "$3" ]; then
    [ "$status" = "$4" ] || fail "$1 $2: \"$3\" is right, but the exit status should be $4. It was $status."
    return 0
  fi
  case $out in
    *"<"*">"*) fail "$1 $2, and your script printed the page itself. Only one line should come out: $3" ;;
    OK*) [ "$4" = 0 ] || fail "$1 $2, but your script says: ${out%%$'\n'*}" ;;
  esac
  fail "$1 $2. The script should print \"$3\". It printed: ${out:-nothing}"
}
codes=(503 200 404 500)
for n in 0 1 2 3; do
  code=${codes[n]} word=PROBLEM expected=1
  [ "$code" != 200 ] || word=OK expected=0
  out=$(cat "$sandbox/.$n.out") status=$(cat "$sandbox/.$n.status")
  compare "http://shop.test/${visits[n]}" "answers with $code" "$word $code" "$expected"
done
out=$nobody_out status=$nobody_status
compare http://shop.test:81/ "doesn't answer at all" "PROBLEM 000" 1
pass "Next time, the script will say PROBLEM 503 at the first request, and not OK for the 54th time."
