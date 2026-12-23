# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script clear-labels.sh executable

# The folder is gone: nothing may be deleted, and nothing claimed.
prepare='rm -rf label-queue; mkdir -p labels-to-print; echo keep | tee suppliers.txt "price list.txt" labels-to-print/2204.txt > /dev/null' run_script clear-labels.sh
if [ ! -f "$sandbox/suppliers.txt" ] || [ ! -f "$sandbox/price list.txt" ]; then
  fail "There is no folder ~/label-queue, but the script goes on and deletes the .txt files of the home folder."
fi
[ -f "$sandbox/labels-to-print/2204.txt" ] || fail "The script now empties ~/labels-to-print. Leave the name ~/label-queue in it: the script should stop if there is no such folder."
[ ! -e "$sandbox/label-queue" ] || fail "The script makes a new folder ~/label-queue. If the folder is missing, something is wrong: the script should stop and leave everything alone."
[[ $out != *"is empty"* ]] || fail "Without ~/label-queue nothing is deleted any more. But the script still says: ${out%%$'\n'*}"
[ "$status" != 0 ] || fail "Without ~/label-queue the script stops, but with exit status 0. That tells everybody it worked."

# The folder is there: everything as before.
prepare='mkdir -p label-queue; echo 1 > label-queue/2301.txt; echo 2 > label-queue/2302.txt; echo keep > suppliers.txt; echo keep > "price list.txt"' run_script clear-labels.sh
complaint=${err%$'\n'*} said=${out//$'\n'/ / }
for label in 2301 2302; do
  [ ! -e "$sandbox/label-queue/$label.txt" ] || fail "When ~/label-queue is there, the labels in it should still be deleted. $label.txt isn't.${complaint:+ Bash says: ${complaint#*clear-labels.sh: }}"
done
if [ ! -f "$sandbox/suppliers.txt" ] || [ ! -f "$sandbox/price list.txt" ]; then
  fail "When ~/label-queue is there, the script deletes .txt files of the home folder, too."
fi
[ "$out" = "Label queue is empty." ] || fail "When it has emptied ~/label-queue, the script should print: Label queue is empty.  It printed: ${said:-nothing}"
[ "$status" = 0 ] || fail "It has emptied ~/label-queue, but its exit status is $status. It should be 0: nothing went wrong."
pass "No folder, no deleting: the script stops where the trouble starts."
