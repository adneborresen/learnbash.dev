# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$EXPECTED/site" || exit 1
site=$LEARNER_HOME/site old=0
for file in backup/2026-10/shop.conf backup/mail.conf web/shop.conf.bak; do
  [ -f "$site/$file" ] || fail "The backup ~/site/$file is gone. Press Reset to get it back."
  cmp -s "$site/$file" "$file" || fail "The backup ~/site/$file has changed. Press Reset to get it back: backups should stay as they are."
done
cmp -s "$site/web/readme.txt" web/readme.txt || fail "~/site/web/readme.txt has changed. Only the .conf files should get the new name."

# The first line that isn't as it should be: files with the old name first.
files=(web/shop.conf mail/mail.conf db/db.conf "web/winter sale.conf" partner.conf)
for file in "${files[@]}"; do
  [ -f "$site/$file" ] || fail "~/site/$file is gone. Press Reset to get it back."
  [ -s "$site/$file" ] || fail "~/site/$file is empty now. Press Reset to get it back."
  line=$(grep -m 1 '\bshop\.example\b' "$site/$file") && old=$((old + 1)) example="$line  (~/site/$file)"
done
[ "$old" != 4 ] || ! grep -q harbour-goods "$site/web/shop.conf" || fail "Some lines still have the old name, for example: $example"
[ "$old" != 4 ] || fail "The .conf files still have the old name."
[ "$old" = 0 ] || fail "The old name is still there in $old of the files, for example: $example"
for file in "${files[@]}"; do
  same_text "$site/$file" "$file" && continue
  line=$(grep -vxFf "$file" "$site/$file" | head -n 1)
  fail "This line in ~/site/$file isn't right: ${line:-an empty line}"
done
pass "The new name is everywhere it belongs, and the backups still have the old one."
