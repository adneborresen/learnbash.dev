# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
site=http://shop.test
www=/home/shop/www
diff -rq "$EXPECTED/new-site" "$LEARNER_HOME/new-site" > /dev/null 2>&1 || fail "The files in ~/new-site have changed. Press Reset to get them back: they should only be copied."
unchanged pages.txt || fail "~/pages.txt has changed. Press Reset to get it back."

# 1. The same files on the server. Lines from diff: "Only in FOLDER: NAME" and "Files A and B differ".
# Each becomes a path inside the website, such as pictures/candle.jpg.
[ ! -e "$www/new-site" ] || fail "The new version is one folder too deep, in www/new-site on web01. Visitors still see the old one."
old="" missing="" changed=""
while read -r line; do
  case $line in
    "Only in $www"*) line=${line#"Only in $www"} line=${line/: //} old=${old:-${line#/}} ;;
    "Only in"*) line=${line#"Only in $EXPECTED/new-site"} line=${line/: //} missing=${missing:-${line#/}} ;;
    *) line=${line% differ} changed=${changed:-${line##* and "$www/"}} ;;
  esac
done < <(diff -rq "$EXPECTED/new-site" "$www" 2>&1)
[ -z "$changed" ] || fail "The old version is still online: $changed in www on web01 isn't the one from ~/new-site."
[ -z "$missing" ] || fail "Something from ~/new-site is missing in www on web01: $missing"

# 2. Ask the website itself. All visits in one go: starting curl takes longer than the answers.
mapfile -t pages < "$EXPECTED/pages.txt"
visits=()
for page in "${pages[@]}"; do visits+=(-o /dev/null "$page"); done
mapfile -t codes < <(curl -s -m 10 -w '%{http_code}\n' "${visits[@]}")
for i in "${!pages[@]}"; do
  [ "${codes[i]-000}" != 200 ] || continue
  # The web server keeps the folder it was started in, whatever that one is called now.
  [ "$(readlink "/proc/$(pgrep -f 'httpd -p' | head -n 1)/cwd")" = "$www" ] ||
    fail "The folder www on web01 is a new one, but the web server still shows the one it was started in. Press Reset, and change only what is in www."
  fail "The new version is on web01, but ${pages[i]} answers with ${codes[i]-000}. Visitors can't see that page."
done
[ -z "$old" ] || fail "The new version is online. But something of the old one is still there: $site/$old"

# 3. The report.
report=$LEARNER_HOME/go-live.txt
[ -s "$report" ] || fail "The website is right, with every page. Only the report ~/go-live.txt is missing."
same_text "$report" "$EXPECTED/report" && pass "Version 4.2 is live, and you have seen every page yourself. Good night."
mapfile -t lines < "$report"
mapfile -t wanted < "$EXPECTED/report"
for i in "${!wanted[@]}"; do
  line=${lines[i]-}
  [ "$line" != "${wanted[i]}" ] || continue
  case $line in
    "") fail "The website is right. ~/go-live.txt has ${#lines[@]} lines, but there should be 7: the version and 6 addresses." ;;
    "version 4.1") fail "The website is right now. But the report says version 4.1, so it was written before the new version was online." ;;
    version*) fail "The first line of ~/go-live.txt should be the version that the website gives, in the form: version 1.0  It is: $line" ;;
    [0-9][0-9][0-9]" ${wanted[i]#200 }") fail "The website is right now. But the report still says: $line" ;;
  esac
  [ "$i" -gt 0 ] || fail "The first line of ~/go-live.txt should have the form: version 1.0  It is: $line"
  fail "Line $((i + 1)) of ~/go-live.txt should have the status code and then the address ${wanted[i]#200 }. It is: $line"
done
fail "~/go-live.txt has ${#lines[@]} lines. The version and 6 addresses make 7."
