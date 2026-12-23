# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the count and the word into the answer box first."
given=${given,,}
# "18 kettle", "kettle 18" and "kettle: 18" are all fine.
count=${given//[!0-9]/}
word=${given//[!a-z]/}
if [ "$word" = kettle ]; then
  [ "$count" = 18 ] && pass "kettle, 18 times. That is what they bought, after all."
  [ -n "$count" ] || fail "How often do they use that word? Enter the count as well."
  [ "$count" != 16 ] || fail "kettle is right. 16 lines have that word in them, but some have it more than once."
  fail "kettle is right, but it doesn't occur $count times. Do all the ways to write it count?"
fi
[ -n "$word" ] || fail "Enter the word as well, for example: 7 mug"
if [ "$word" = the ] && [ "$count" = 13 ]; then
  fail "13 is how often \"the\" occurs in small letters. With capitals counted as well, the ranking changes."
fi
real=$(tr -cs 'A-Za-z' '\n' < "$LEARNER_HOME/reviews.txt" | tr '[:upper:]' '[:lower:]' | grep -cxF -- "$word")
[ "$real" != 0 ] || fail "\"$word\" doesn't occur in the reviews as a word of its own. Enter the count and the word, for example: 7 mug"
fail "\"$word\" occurs $real times. Another word occurs more often, if you count all ways to write it."
