# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd /srv/shop || fail "/srv/shop is gone. Press Reset to get it back."
lost=$(sha256sum -c /run/learnbash/needed.sha256 2> /dev/null | grep -m 1 -v ': OK$')
[ -z "$lost" ] || fail "/srv/shop/${lost%: FAILED*} is missing or has changed, and the shop needs it. Press Reset to get it back."

used=$(df --output=pcent /srv/shop | tail -n 1)
used=${used//[ %]/}
status=$(as_learner bin/shopctl status)
stopped=$(grep -m 1 NOT <<<"$status")
[ "$used" -le 50 ] || fail "/srv/shop is still $used% full."
[ -z "$stopped" ] || fail "There is room again, but not every service is running: ${stopped%%:*} isn't."
[ "$(grep -c ': running' <<<"$status")" = 3 ] || fail "~/bin/shopctl status doesn't list three running services any more. Press Reset to get it back."
pass "The space is free again, and all three services are running."
