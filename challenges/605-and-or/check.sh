# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged check-prices.sh || fail "~/check-prices.sh has changed. Press Reset to get it back; only ~/open-shop.sh needs a change."
need_script open-shop.sh executable

# The check brings its own prices and banners.
yesterday='mkdir -p banners website; echo "mug 7.90" > website/prices.txt; echo yesterday > website/banner.txt; echo standard > banners/standard.txt'

prepare="$yesterday; echo 'mug ' > new-prices.txt; echo today > banners/today.txt" run_script open-shop.sh
prices=$(cat "$sandbox/website/prices.txt" 2>&1) banner=$(cat "$sandbox/website/banner.txt" 2>&1)
[ "$prices" = "mug " ] && fail "check-prices.sh found a product without a price, but the new prices went to the website anyway."
[ "$prices" = "mug 7.90" ] || fail "When check-prices.sh finds a mistake, ~/website/prices.txt should stay as it is. It has changed."
[ "$banner" = standard ] && fail "The prices are safe now. But there was a banner for today, and the website shows the standard one."
[ "$banner" = today ] || fail "There was a banner for today, but it isn't in ~/website/banner.txt."

prepare="$yesterday; echo 'mug 8.50' > new-prices.txt; rm -f banners/today.txt" run_script open-shop.sh
prices=$(cat "$sandbox/website/prices.txt" 2>&1) banner=$(cat "$sandbox/website/banner.txt" 2>&1)
[ "$prices" = "mug 8.50" ] || fail "On a morning with correct prices, check-prices.sh succeeds, but the new prices don't get to the website."
[ "$banner" = standard ] || fail "On a morning without a banner for today, the website should get the standard one. It still has yesterday's."

# An ordinary day. Without a standard banner, cp complains if the script asks for it.
prepare="$yesterday; echo 'mug 8.80' > new-prices.txt; echo today > banners/today.txt; rm -f banners/standard.txt" run_script open-shop.sh
prices=$(cat "$sandbox/website/prices.txt" 2>&1) banner=$(cat "$sandbox/website/banner.txt" 2>&1)
if [ "$prices" != "mug 8.80" ] || [ "$banner" != today ]; then
  fail "On a day with correct prices and a banner for today, both should get to the website. They don't."
fi
[[ $err != *standard.txt* ]] || fail "There was a banner for today, but the script copies the standard one as well. Copy it only if copying today's banner fails."
pass "Prices only go online when they are right, and there is always a banner."
