# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
site=http://localhost:8080
[ -d "$LEARNER_HOME/site" ] || fail "There is no ~/site any more. Press Reset to get it back."

# visit URL: sets $code and saves the page.
page=/run/learnbash/page
visit() { code=$(curl -s -m 5 -o "$page" -w '%{http_code}' "$site$1"); }

for url in /sale/winter/ /sale/winter/prices.txt /sale/summer/ /; do
  visit "$url"
  [ "$code" = 403 ] && fail "$site$url still answers 403 Forbidden."
  [ "$code" = 200 ] || fail "$site$url now answers with status $code. Are all files of the site still where they were?"
  file=$url
  [[ $file = */ ]] && file+=index.html
  cmp -s "$page" "$EXPECTED/site$file" || fail "$site$url answers, but not with the page that was there before."
done

unchanged site/drafts/january.html || fail "The visitors get in again, but ~/site/drafts/january.html isn't as it was. Press Reset to get it back."
visit /drafts/january.html
[ "$code" = 200 ] && fail "The sale works, but now everybody can read the drafts too: $site/drafts/january.html"
open=$(find "$LEARNER_HOME/site" -perm -o+w ! -type l | head -n 1)
[ -z "$open" ] || fail "The sale works, but now every user of this machine may change ${open/#"$LEARNER_HOME"/\~}. The web server only has to read."
pass "The sale is open again, and the drafts are still closed."
