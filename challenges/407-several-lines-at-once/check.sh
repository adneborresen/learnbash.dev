# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/notice.txt
[ -e "$file" ] || fail "There is no ~/notice.txt yet. If your terminal shows only >, Bash is still waiting for the line that ends your text."
[ -f "$file" ] || fail "~/notice.txt should be a file."
same_text "$file" "$EXPECTED/notice.txt" && pass "Five lines in one go, and every price is right."

mapfile -t wanted < "$EXPECTED/notice.txt"
mapfile -t lines < "$file"
text=$(< "$file")
[ -n "$text" ] || fail "~/notice.txt is empty: the lines you typed didn't reach it."
# shellcheck disable=SC2016 # these are dollar signs in the text, not variables
[[ $text != *'$'* && $text == *"Gift cards"* ]] && fail "The prices are damaged. ~/notice.txt says: ${text#*$'\n'}"
[[ $'\n'$text$'\n' =~ $'\n'[[:space:]]*(EOF|END|\'EOF\')[[:space:]]*$'\n' ]] && fail "The word that marks the end, ${BASH_REMATCH[1]}, is in ~/notice.txt too. It must be alone on its line, without spaces around it."
[[ $text == "> "* ]] && fail "The lines in ~/notice.txt start with \"> \". Bash shows that sign by itself; it isn't part of what you type."
[[ $text == *"It’s"* ]] && fail "The apostrophe in \"It's\" is a curly one in ~/notice.txt, as phones like to type it. The notice has the straight one: '"
for i in "${!wanted[@]}"; do
  [ "${lines[i]-}" = "${wanted[i]}" ] && continue
  ((i < ${#lines[@]})) || fail "~/notice.txt ends after line ${#lines[@]}. The notice has five lines."
  [ -n "${wanted[i]}" ] || fail "Line $((i + 1)) of ~/notice.txt should be blank, but it is \"${lines[i]}\"."
  fail "Line $((i + 1)) of ~/notice.txt should be \"${wanted[i]}\", but it is \"${lines[i]}\"."
done
fail "The five lines are right, but ~/notice.txt goes on after them: it has ${#lines[@]} lines."
