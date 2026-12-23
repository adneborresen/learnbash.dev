# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged office/postage.txt ||
  fail "~/office/postage.txt isn't the office's list any more. Press Reset to get it back; only the packing table needs a change."

[ ! -L "$LEARNER_HOME/packing-table" ] ||
  fail "The whole folder ~/packing-table is a link now, so Leila's other files aren't in it. Only postage.txt should be a link."
link=$LEARNER_HOME/packing-table/postage.txt
if [ ! -L "$link" ]; then
  [ -e "$link" ] || fail "There is no ~/packing-table/postage.txt now. A link with exactly this name should be there."
  [ "$link" -ef "$LEARNER_HOME/office/postage.txt" ] &&
    fail "~/packing-table/postage.txt is a second name for today's file, a hard link. When the office puts a new file in its place, Leila keeps the old one. Make a symbolic link."
  cmp -s "$link" "$LEARNER_HOME/office/postage.txt" &&
    fail "~/packing-table/postage.txt is a copy of the new list. It would be out of date again after the next change."
  fail "~/packing-table/postage.txt is still a file of its own, not a link to the office's list."
fi

to=$(readlink "$link")
if [ ! -e "$link" ]; then
  # shellcheck disable=SC2088
  [[ $to == "~"* ]] && fail "The link leads to a folder that is really called \"~\". Quotes keep the shell from replacing ~ with your home folder."
  [[ $to == /* ]] && fail "~/packing-table/postage.txt is a link, but it leads to $to, and nothing is there."
  fail "~/packing-table/postage.txt is a link to \"$to\". That path is followed from the folder the link is in, ~/packing-table, and nothing is there."
fi
[ "$link" -ef "$LEARNER_HOME/office/postage.txt" ] || fail "~/packing-table/postage.txt is a link, but it leads to $to and not to the office's list."
pass "One list, two ways to it: when the office changes the postage, the packing table knows at once."
