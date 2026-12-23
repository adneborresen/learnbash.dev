# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=shop/prices/cups.csv
cd "$LEARNER_HOME" || exit 1
unchanged backups/shop-2026-12-22.tar.gz || fail "The backup itself has changed. Press Reset to get it back."
for other in orders.csv prices/bowls.csv prices/trays.csv; do
  [ -f "shop/$other" ] || fail "~/shop/$other is gone. Press Reset to get it back."
  cmp -s "shop/$other" "$EXPECTED/shop/$other" || fail "~/shop/$other has lost what was added to it since the backup. Press Reset, then bring back only the one file."
done
if [ ! -e "$file" ]; then
  elsewhere=$(find . -name cups.csv ! -path './shop/archive/*' 2> /dev/null | head -n 1)
  [ -z "$elsewhere" ] || fail "cups.csv is back, but not in its place. It is now ~/${elsewhere#./}"
  fail "There is no ~/$file yet."
fi
[ -f "$file" ] || fail "~/$file should be a file."
cmp -s "$file" "$EXPECTED/cups-2025.csv" && fail "This is the price list from 2025. The archive has another cups.csv, the one that was in ~/shop/prices."
cmp -s "$file" "$EXPECTED/$file" || fail "~/$file doesn't have the contents it has in the backup."
extra=$(diff -rq shop "$EXPECTED/shop" | head -n 1)
[ -z "$extra" ] || fail "The file is back, but something else in ~/shop is different now: ${extra//"$EXPECTED"/the original}"
pass "cups.csv is back in its place, and today's work is still there."
