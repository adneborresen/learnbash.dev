# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
list=$LEARNER_HOME/changed.txt
if [ ! -f "$list" ]; then
  [ -f "$LEARNER_HOME/website/changed.txt" ] && fail "Your list is in the website folder. It should be ~/changed.txt."
  fail "There is no ~/changed.txt yet."
fi
[ -s "$list" ] || fail "~/changed.txt is empty: nothing passed the test. A sign in front of the number of days says \"less than\" or \"more than\"."

# The paths as seen from ~/website, sorted.
sed -E 's#^(/home/learner|~|\.)/##; s#^\./##; s#^website/##; /^$/d' "$list" | sort > "$EXPECTED/found"
cd "$LEARNER_HOME/website" || fail "The folder ~/website is gone. Press Reset to get it back."
twice=$(uniq -d "$EXPECTED/found" | head -n 1)
[ -z "$twice" ] || fail "~/changed.txt has more than one line for $twice. Each file should be there once."

mapfile -t extra < <(comm -13 "$EXPECTED/changed.txt" "$EXPECTED/found")
missing=$(comm -23 "$EXPECTED/changed.txt" "$EXPECTED/found" | wc -l)
for file in "${extra[@]}"; do
  if [ "$file" = website ] || [ -d "$file" ]; then fail "~/changed.txt has a folder in it: $file. Only files count."; fi
  [ -f "$file" ] || fail "~/changed.txt has a line that isn't the path of a file in ~/website: $file"
done
if ((${#extra[@]} > 0)); then
  days=$((($(date +%s) - $(stat -c %Y "${extra[0]}")) / 86400))
  if ((missing == 5)); then
    fail "The list has the older files, and none of the 5 that were changed in the last 7 days. ${extra[0]} is $days days old."
  fi
  fail "${extra[0]} is in the list, but it was last changed $days days ago."
fi
((missing == 0)) || fail "$((5 - missing)) of the 5 files changed in the last 7 days are in ~/changed.txt."
pass "5 files out of 30 to look at, and data/prices.csv is one of them. That's a good place to start."
