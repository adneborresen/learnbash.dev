# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
site=http://localhost:8080
[ -d "$LEARNER_HOME/site" ] || fail "There is no ~/site any more. Press Reset to get it back."

# All visits in one go: starting curl takes longer than the answers.
open=(/sale/winter/ /sale/winter/prices.txt /sale/summer/ /)
visits=()
for url in "${open[@]}" /drafts/january.html; do visits+=(-o "/run/learnbash/page${#visits[@]}" "$site$url"); done
mapfile -t codes < <(curl -s -m 10 -w '%{http_code}\n' "${visits[@]}")

for i in "${!open[@]}"; do
  url=${open[i]} code=${codes[i]-000}
  [ "$code" = 403 ] && fail "$site$url still answers 403 Forbidden."
  [ "$code" = 200 ] || fail "$site$url now answers with status $code. Are all files of the site still where they were?"
  file=$url
  [[ $file = */ ]] && file+=index.html
  cmp -s "/run/learnbash/page$((i * 3))" "$EXPECTED/site$file" || fail "$site$url answers, but not with the page that was there before."
done

unchanged site/drafts/january.html || fail "The visitors get in again, but ~/site/drafts/january.html isn't as it was. Press Reset to get it back."
[ "${codes[4]}" = 200 ] && fail "The sale works, but now everybody can read the drafts too: $site/drafts/january.html"
loose=$(find "$LEARNER_HOME/site" -perm -o+w ! -type l | head -n 1)
[ -z "$loose" ] || fail "The sale works, but now every user of this machine may change ${loose/#"$LEARNER_HOME"/\~}. The web server only has to read."
pass "The sale is open again, and the drafts are still closed."
