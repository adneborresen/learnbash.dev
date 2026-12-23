# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=/etc/alarm/closed-days
[ -f "$file" ] || fail "The file $file is gone. Press Reset to get it back."

if ! same_text "$file" "$EXPECTED/after"; then
  same_text "$file" "$EXPECTED/before" && fail "The date isn't in $file yet: the list is still as it was."
  [ "$(cat "$file")" = 2027-01-02 ] && fail "2027-01-02 is now the only line in the list. The other days are gone: press Reset, and this time add to the file."
  [ "$(grep -cFx 2027-01-02 "$file")" -gt 1 ] && fail "2027-01-02 is in the list more than once now. Take the extra line out, for example with: sudo nano $file"
  grep -qFx 2027-01-02 "$file" || fail "The list has changed, but there is no line that says exactly 2027-01-02."
  fail "2027-01-02 is in the list, but it isn't the last line, or another line has changed. Look at it with: sudo cat $file"
fi

read -r letters owner < <(stat -c '%A %U:%G' "$file")
[ "$owner" = root:root ] || fail "The date is in the list, but the file belongs to $owner now. It should belong to root:root, so that only root can change it."
[ "$letters" = "-rw-r-----" ] || fail "The date is in the list, but the file's permissions are $letters now. They were -rw-r-----, and other people should still be kept out."
read -r letters owner < <(stat -c '%A %U:%G' /etc/alarm)
[ "$letters $owner" = "drwxr-xr-x root:root" ] || fail "The date is in the list, but the folder /etc/alarm is $letters and belongs to $owner now. It was drwxr-xr-x and root:root."
pass "On 2 January the alarm stays on, and the list still belongs to root alone."
