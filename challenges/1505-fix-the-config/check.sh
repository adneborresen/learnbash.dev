# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=/etc/shop/shop.conf old=$EXPECTED/before.txt after=$EXPECTED/after.txt
note="# 2027-02-08 Minh: the database is on db2 now"
[ -f "$file" ] || fail "$file is gone, and the shop can't start without it. Press Reset to get it back."

if ! same_text "$file" "$after"; then
  if cmp -s "$file" "$old"; then
    pgrep -x vi > /dev/null && fail "$file on the disk is still the old one. What you have done so far exists only in the editor: it isn't saved yet."
    fail "$file hasn't changed yet. If you have corrected it, did the editor tell you that it can't write to this file?"
  fi
  # Whatever wasn't on the list must still be there, and nothing else.
  grep -qF db21.internal "$file" && fail "The server for the reports is db21.internal now. It was db11.internal, another machine, and it hasn't moved."
  line=$(grep -vxFf "$file" "$EXPECTED/stay.txt" | head -n 1)
  [ -z "$line" ] || fail "This line isn't on Minh's list, but it has changed or is missing: $line"
  line=$(grep -vxFf "$after" "$file" | grep -vxFf "$old" | grep -v -e db1.internal -e db2.internal | head -n 1)
  [[ $line =~ ^#\ *debug ]] && fail "\"$line\" is a note now, but it is still in the file. Minh wants the line removed."
  if [[ $line == "#"* || $line == *Minh* ]] && ! grep -qxF "$note" "$file"; then
    fail "Minh's note should read exactly: $note  But there is: $line"
  fi
  [ -z "$line" ] || fail "This line shouldn't be in the file: \"$line\""
  line=$(awk 'NR == FNR { n[$0]++; next } ($0 in n) && --n[$0] < 0 { print "\"" $0 "\""; exit }' "$after" "$file")
  [ "$line" = '""' ] && fail "There is an empty line in the file that wasn't there before."
  [ "$line" = '"debug = off"' ] && fail "\"debug = off\" is in the file twice now. The line \"debug = on\" should be removed, not changed."
  [ -z "$line" ] || fail "This line is in the file once too often: $line"
  # Then the four corrections.
  missing=()
  [ "$(head -n 1 "$file")" = "$note" ] || missing+=("Minh's note isn't the first line.")
  left=$(grep -oF db1.internal "$file" | wc -l)
  ((left == 0)) || missing+=("the old name db1.internal is still there, $left of 7 times.")
  ! grep -qx "debug = on" "$file" || missing+=("the line \"debug = on\" is still there.")
  grep -qx "timeout = 30" "$file" || missing+=("timeout = 30 isn't there.")
  ((${#missing[@]} == 0)) || fail "$((4 - ${#missing[@]})) of 4 corrections saved. Look again: ${missing[0]}"
  line=$(grep -vxFf "$file" "$after" | head -n 1)
  [ -z "$line" ] || fail "All four corrections are there, but one line should read exactly: $line"
  fail "All four corrections are there, but the order of the lines has changed."
fi

read -r letters owner < <(stat -c '%A %U:%G' "$file")
[ "$owner" = root:root ] || fail "The settings are right, but the file belongs to $owner now. It belonged to root:root."
[ "$letters" = "-rw-r--r--" ] || fail "The settings are right, but the file's permissions are $letters now. They were -rw-r--r--: everybody may read it, and only root may change it."
pass "The shop finds its database again, and nothing else in its settings has changed."
