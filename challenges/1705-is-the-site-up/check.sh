# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script watch-site.sh executable

# A web server of the check's own with two sites, shop and blog. Each answers
# with the status in the file of its name; "slow" is an answer after 8 seconds.
# Folder and port are new for every check: no script remembers the addresses,
# and a server that was left behind isn't in the way.
web=$(mktemp -d /tmp/web.XXXXXX)
server="httpd -p 127.0.0.1:$((20000 + RANDOM % 10000))"
trap 'pkill -f "$server"; rm -rf "$web"' EXIT
mkdir -m 755 "$web/cgi-bin"
# shellcheck disable=SC2016 # runs in the web server
printf '%s\n' '#!/bin/sh' 'name=${REQUEST_URI%/}' 'read -r status < "../${name##*/}"' \
  '[ "$status" != slow ] || { sleep 8; status=200; }' \
  'printf "Status: %s Test\r\nContent-Type: text/plain\r\n\r\nHello\n" "$status"' > "$web/cgi-bin/index.cgi"
echo 200 > "$web/shop"
echo slow > "$web/blog"
chmod 755 "$web" "$web/cgi-bin/index.cgi"
chown learner "$web/shop"
# shellcheck disable=SC2086 # several words
busybox-extras $server -u nobody -h "$web" < /dev/null > /dev/null 2>&1
site=http://${server##* }/${web##*.}
nobody=http://127.0.0.1:1/${web##*.}/

# One run for all calls. The text messages of each go into .N.texts.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='printf "%s\n" "#!/bin/bash" "echo \"\$*\" >> ~/.texts" > .send; chmod 755 .send; mv -f .send send-text.sh
  n=0
  try() {
    : > .texts
    ./watch-site.sh "$@" > .$n.out 2>&1; echo $? > .$n.status; printf "%s" "$(<.texts)" > .$n.texts; n=$((n + 1))
  }
  try "$site/shop/"; echo 503 > "$web/shop"; try "$site/shop/"; echo 500 > "$web/shop"; try "$site/shop/"
  try "$nobody"; echo 200 > "$web/shop"; try "$site/shop/"; try "$site/blog/"'
prepare="web='$web' site='$site' nobody='$nobody'; $prepare" seconds=28 run_script watch-site.sh

# call N STATUS TEXT SITUATION: what that call did.
call() {
  local texts state out
  texts=$(<"$sandbox/.$1.texts") state=$(<"$sandbox/.$1.status") out=$(<"$sandbox/.$1.out")
  if [ "$texts" != "$3" ]; then
    [ -n "$3" ] || fail "$4: no text message should go out. This one did: ${texts%%$'\n'*}${out:+  The script printed: ${out%%$'\n'*}}"
    fail "$4: the text message should be: $3  It was: ${texts:-none}${out:+  The script printed: ${out%%$'\n'*}}"
  fi
  [ "$state" = "$2" ] || fail "$4: the exit status should be $2. It was $state."
  [ -z "$out" ] || fail "$4: the script should print nothing, neither on the normal nor on the error output. It printed: ${out%%$'\n'*}"
}
call 0 0 "" "A site is checked for the first time, and it is up"
call 1 1 "DOWN: $site/shop/ (503)" "The site was up, and now it answers with status 503"
call 2 1 "" "The site was down with status 503, and a minute later it is still down, with status 500"
call 3 1 "DOWN: $nobody (no answer)" "While one site is down, another one is checked for the first time, and nothing answers there"
call 4 0 "UP: $site/shop/" "The first site is up again"
call 5 1 "DOWN: $site/blog/ (no answer)" "A site is checked for the first time, and it needs 8 seconds for its answer"

[ "$status" = 2 ] || fail "Without an address, the exit status should be 2. It was $status."
[[ $err == *[Uu]sage:*"watch-site.sh URL"* ]] || fail "Without an address, the script should print on the error output: Usage: ./watch-site.sh URL  It printed: ${err:-nothing}"
[ -z "$out" ] || fail "Without an address, the usage line belongs on the error output. On the normal output there is: ${out%%$'\n'*}"
pass "One message when it breaks, one when it's back, and a quiet night in between."
