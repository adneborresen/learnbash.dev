# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
diff -r "$LEARNER_HOME/disk2/shop-data" "$EXPECTED/data" > /dev/null 2>&1 ||
  fail "The shop's data in ~/disk2/shop-data isn't complete any more. Press Reset to get it back."
[ -d "$LEARNER_HOME/shop/data" ] || fail "There is no ~/shop/data any more, and the shop needs it. Press Reset to get it back."
for old in "$EXPECTED"/backups/*; do
  unchanged "backups/${old##*/}" || fail "The older archive ~/backups/${old##*/} is gone or has changed. Press Reset to get it back."
done
need_script backup.sh executable

name=shop-$(date +%F).tar.gz
fresh="rm -f 'backups/$name'"

# Everything there is gets packed.
seconds=12 prepare=$fresh run_script backup.sh
archive=$sandbox/backups/$name
[ -s "$archive" ] || fail "After ./backup.sh there is no archive ~/backups/$name.${err:+ It said: ${err%%$'\n'*}}"
rm -rf /run/learnbash/unpacked   # from an earlier check
mkdir /run/learnbash/unpacked
tar -xzf "$archive" -C /run/learnbash/unpacked 2> /dev/null || fail "~/backups/$name can't be unpacked with tar -xzf."
top=$(find /run/learnbash/unpacked -name customers.csv -printf '%h\n' | head -n 1)
if [ -z "$top" ]; then
  [ -n "$(find /run/learnbash/unpacked -type l)" ] && fail "The archive now contains a link to the data, but not one of the files."
  fail "The archive that ./backup.sh makes still doesn't contain customers.csv. It has $(tar -tzf "$archive" | grep -c .) entries."
fi
problem=$(diff -rq "$EXPECTED/data" "$top" | grep -v -m 1 "^Only in $top")
case $problem in
  "") ;;
  Only*)
    problem=${problem#"Only in $EXPECTED/data"}
    fail "The archive isn't complete: ~/shop/data${problem/: //} is missing." ;;
  *) fail "The archive has all files, but not all of them are as they are in ~/shop/data." ;;
esac
[ "$status" = 0 ] || fail "./backup.sh packs everything, but ends with exit status $status as if it had failed."
[[ $out == *"Backup finished: "* ]] || fail "./backup.sh packs everything, but doesn't say so any more. It should print: Backup finished: …"

# When there is nothing to pack, it says so.
nothing_there() {
  [ "$status" != 0 ] || fail "When $1, ./backup.sh still reports success (exit status 0)."
  [ -n "$err" ] || fail "When $1, ./backup.sh prints nothing on standard error. A message there should say what is wrong."
  [[ $out != *"Backup finished"* ]] || fail "When $1, ./backup.sh fails, but still prints: Backup finished"
  [ ! -e "$sandbox/backups/$name" ] || fail "When $1, ./backup.sh reports the problem, but leaves an archive behind that looks like a backup."
}
seconds=12 prepare="$fresh; rm -rf disk2/shop-data/* disk2/shop-data/.[!.]*" run_script backup.sh
nothing_there "~/shop/data is empty"
seconds=12 prepare="$fresh; rm -rf disk2/shop-data shop/data" run_script backup.sh
nothing_there "~/shop/data doesn't exist"
pass "Everything is in the archive, and a backup without data doesn't pass for one any more."
