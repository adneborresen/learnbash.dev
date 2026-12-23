# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the name of the file into the answer box first."
# ls shows a name with a space in quotes, and people copy those, or the whole path.
given=${given//[\'\"\\]/}
given=${given##*/}
[ "$given" = "delivery terms.txt" ] && pass "delivery terms.txt was changed last, on 26 November at 17:42:51."
[ "$given" = "delivery terms" ] && fail "Almost: enter the complete name, with its ending."
[ -f "$LEARNER_HOME/shared/$given" ] || fail "There is no file with exactly that name in ~/shared. Enter the complete name, with its ending."
[ "$given" = "inventory hall B.txt" ] && fail "Very close: that file and one other were changed in the same minute. Which of the two came last?"
fail "$given was changed on $(LC_ALL=C date -r "$LEARNER_HOME/shared/$given" '+%-d %B %Y at %H:%M'). Another file was changed after that."
