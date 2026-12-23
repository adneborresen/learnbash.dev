# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script workload.sh executable

# The check brings its own tickets, and an old list. The script runs twice.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf tickets workload.txt; mkdir tickets
  t() { local i; for ((i = 0; i < $2; i++)); do echo "open;$i;open box"; done > "tickets/$1.txt"; echo "closed;99;return" >> "tickets/$1.txt"; }
  t Akiko 9; t "Bea Roth" 12; t Dao 0; t Emil 103; t Yara 8
  echo "50 Somebody from last week" > workload.txt
  ./workload.sh > /dev/null 2>&1' run_script workload.sh
[ -f "$sandbox/workload.txt" ] || fail "After ./workload.sh there is no ~/workload.txt."
list=$(<"$sandbox/workload.txt")
want=$'103 Emil\n12 Bea Roth\n9 Akiko\n8 Yara\n0 Dao'
[ "$list" != "$want" ] || pass "Everybody is on the list, once, with the longest queue at the top."

shown=${list//$'\n'/, }
lines=0
[ -z "$list" ] || lines=$(grep -c '' <<<"$list")
[ -n "$list" ] || {
  [ -z "$out" ] || fail "~/workload.txt is empty after ./workload.sh. The lines came out on the screen instead, the first one is: ${out%%$'\n'*}"
  fail "~/workload.txt is empty after ./workload.sh.${err:+  Bash says: ${err%%$'\n'*}}"
}
[ "$list" != "50 Somebody from last week" ] ||
  fail "./workload.sh didn't change ~/workload.txt: it still has an old line from before.${out:+ The lines came out on the screen, the first one is: ${out%%$'\n'*}}"
[[ $list != *"last week"* ]] || fail "~/workload.txt still has a line that was in it before the script ran. Every run should make the list afresh."
[ "$lines" != 1 ] || fail "With five colleagues, ~/workload.txt has a single line: $list"
[ "$lines" = 5 ] || fail "With five colleagues, ~/workload.txt should have 5 lines after two runs of ./workload.sh. It has $lines."
[ "$(sort <<<"$list")" = "$(sort <<<"$want")" ] || fail "~/workload.txt has 5 lines, but they aren't right. It should be like \"12 Bea Roth\". It says: $shown"
case $shown in
  "0 Dao, 8 Yara, 9 Akiko, 12 Bea Roth, 103 Emil") fail "All five are on the list, but the smallest number is at the top. The largest should be there." ;;
  "9 Akiko, 8 Yara, 12 Bea Roth"*) fail "All five are on the list, but it's sorted as text: 9 is above 12 and 103. Compare the numbers." ;;
esac
fail "All five are on the list, but not with the largest number at the top. It says: $shown"
