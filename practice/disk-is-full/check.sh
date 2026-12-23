# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd /srv/shop || fail "/srv/shop is gone. Press Reset to get it back."
lost=$(sha256sum -c /run/learnbash/needed.sha256 2> /dev/null | grep -m 1 -v ': OK$')
[ -z "$lost" ] || fail "/srv/shop/${lost%: FAILED*} is missing or has changed, and the shop needs it. Press Reset to get it back."

# free: KB left on the disk of the shop.
free=$(df -k --output=avail /srv/shop | tail -n 1)
if ! as_learner bin/orders status > /dev/null; then
  [ "$free" -gt 500 ] && fail "There is room on /srv/shop again, but the orders service isn't running yet."
  fail "The orders service isn't running, and it can't: only $((free)) KB of /srv/shop are free."
fi
[ -f journal ] || fail "The orders service is running, but its file /srv/shop/journal is gone. Stop it and start it again."
[ "$free" -ge 1000 ] || fail "The orders service is running, but only $((free)) KB of /srv/shop are free. Something large is still there."
pass "Orders are coming in again, and there is room for the next ones."
