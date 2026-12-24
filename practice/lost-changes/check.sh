# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
[ -f "$LEARNER_HOME/shop/settings.conf" ] || fail "There is no ~/shop/settings.conf any more, and the shop needs it. Press Reset to get it back."
crontab -u learner -l 2> /dev/null | grep -qxF -- "$(< "$EXPECTED/crontab")" ||
  fail "The line for collect-settings isn't in your crontab as before. Press Reset to get it back: what runs there is needed."
need_script bin/collect-settings executable

# next_minute [CODE]: what the shop reads after the job has run again, in a copy of the home
# folder. CODE is what another team does before that.
next_minute() {
  prepare="${1-}
echo 'bin/collect-settings; cat shop/settings.conf' > .next-minute.sh" run_script .next-minute.sh
}
setting() { grep -m 1 "^$1=" <<<"$out" | cut -d = -f 2-; }
next_minute
value=$(setting free_shipping_from)
if [ "$value" != 40 ]; then
  now=$(grep -m 1 '^free_shipping_from=' "$LEARNER_HOME/shop/settings.conf")
  [ "$now" = free_shipping_from=40 ] && fail "At the moment ~/shop/settings.conf says 40, but within a minute it will be ${value:-gone} again."
  fail "~/shop/settings.conf says free_shipping_from=${value:-nothing}, not 40."
fi
sort <<<"$out" | diff - "$EXPECTED/settings.sorted" > /run/learnbash/differences ||
  fail "free_shipping_from is 40 and stays, but another setting isn't as before: $(sed -n 's/^[<>] //p' /run/learnbash/differences | head -n 1)"

next_minute 'sed -i "s/^rate_usd=.*/rate_usd=1.11/" settings.d/30-rates.conf; echo desk=290 >> settings.d/20-prices.conf'
{ [ "$(setting rate_usd)" = 1.11 ] && [ "$(setting desk)" = 290 ]; } ||
  fail "free_shipping_from stays 40, but nothing else changes in ~/shop/settings.conf either: new prices and exchange rates don't arrive there any more."
[ "$(setting free_shipping_from)" = 40 ] || fail "When another team changes a setting, free_shipping_from is $(setting free_shipping_from) again."
pass "Free shipping starts at 40 now, and it stays that way."
