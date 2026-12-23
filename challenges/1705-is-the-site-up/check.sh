# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script watch-site.sh executable

# A web server of the check's own with two sites, shop and blog. Each answers
# with the status in the file of its name; "slow" is an answer after 8 seconds.
web=$(mktemp -d /tmp/web.XXXXXX)
server="httpd -p 127.0.0.1:8123"
trap 'pkill -f "$server"; rm -rf "$web"' EXIT
mkdir "$web/cgi-bin"
cat > "$web/cgi-bin/index.cgi" <<'END'
#!/bin/sh
name=${REQUEST_URI%/}
read -r status < "../${name##*/}"
[ "$status" != slow ] || { sleep 8; status=200; }
printf 'Status: %s Test\r\nContent-Type: text/plain\r\n\r\nHello\n' "$status"
END
chmod 755 "$web" "$web/cgi-bin" "$web/cgi-bin/index.cgi"
echo 200 | tee "$web/shop" "$web/blog" > /dev/null
chown learner "$web/shop" "$web/blog"
pkill -f "$server"
# shellcheck disable=SC2086 # several words
busybox-extras $server -u nobody -h "$web" < /dev/null > /dev/null 2>&1
# The addresses are new for every check, so nothing remembers them yet.
site=http://127.0.0.1:8123/${web##*.}
nobody=http://127.0.0.1:8124/${web##*.}/

# One run for all calls. The text messages of each go into .N.texts.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='printf "%s\n" "#!/bin/bash" "echo \"\$*\" >> ~/.texts" > .send; chmod 755 .send; mv -f .send send-text.sh
  n=0
  try() {
    : > .texts
    ./watch-site.sh "$@" > .$n.out 2>&1; echo $? > .$n.status; printf "%s" "$(<.texts)" > .$n.texts; n=$((n + 1))
  }
  try "$site/shop/"; echo 503 > "$web/shop"; try "$site/shop/"; echo 500 > "$web/shop"; try "$site/shop/"
  try "$site/blog/"; echo 200 > "$web/shop"; try "$site/shop/"; try "$nobody"; echo slow > "$web/blog"; try "$site/blog/"'
prepare="web='$web' site='$site' nobody='$nobody'; $prepare" seconds=28 run_script watch-site.sh

# call N URL STATUS TEXT SITUATION: what that call did.
call() {
  local texts state out
  texts=$(<"$sandbox/.$1.texts") state=$(<"$sandbox/.$1.status") out=$(<"$sandbox/.$1.out")
  if [ "$texts" != "$4" ]; then
    [ -n "$4" ] || fail "$5: no text message should go out. This one did: ${texts%%$'\n'*}${out:+  The script printed: ${out%%$'\n'*}}"
    fail "$5: the text message should be: $4  It was: ${texts:-none}${out:+  The script printed: ${out%%$'\n'*}}"
  fi
  [ "$state" = "$3" ] || fail "$5: the exit status should be $3. It was $state."
  [ -z "$out" ] || fail "$5: the script should print nothing, neither on the normal nor on the error output. It printed: ${out%%$'\n'*}"
}
call 0 shop 0 "" "A site is checked for the first time, and it is up"
call 1 shop 1 "DOWN: $site/shop/ (503)" "The site was up, and now it answers with status 503"
call 2 shop 1 "" "The site was down with status 503, and a minute later it is still down, with status 500"
call 3 blog 0 "" "While one site is down, another one is checked for the first time, and it is up"
call 4 shop 0 "UP: $site/shop/" "The first site is up again"
call 5 nobody 1 "DOWN: $nobody (no answer)" "Nothing answers at an address that is checked for the first time"
call 6 blog 1 "DOWN: $site/blog/ (no answer)" "A site that was up needs 8 seconds for its answer now"

[ "$status" = 2 ] || fail "Without an address, the exit status should be 2. It was $status."
[[ $err == *[Uu]sage:*"watch-site.sh URL"* ]] || fail "Without an address, the script should print on the error output: Usage: ./watch-site.sh URL  It printed: ${err:-nothing}"
[ -z "$out" ] || fail "Without an address, the usage line belongs on the error output. On the normal output there is: ${out%%$'\n'*}"
pass "One message when it breaks, one when it's back, and a quiet night in between."
