# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh

# The paths in a list, as seen from ~/receipts, sorted.
paths_in() { sed -E 's#^(/home/learner|~|\.)/##; s#^\./##; s#^receipts/##; /^$/d' "$1" | sort; }

for list in too-big ready; do
  [ -f "$LEARNER_HOME/$list.txt" ] || fail "There is no ~/$list.txt yet."
done
cd "$EXPECTED" || exit 1
for list in too-big ready; do
  [ $list = ready ] && other=too-big || other=ready
  [ -s "$LEARNER_HOME/$list.txt" ] ||
    fail "~/$list.txt is empty: no file passed that test. Remember that find rounds sizes up to whole units before it compares."
  paths_in "$LEARNER_HOME/$list.txt" > found
  name=$(grep -v / found | grep -vx receipts | head -n 1)
  [ -z "$name" ] || [ -d "$LEARNER_HOME/receipts/$name" ] ||
    fail "~/$list.txt should have the path of each file, with its folder. This line has none: $name"
  twice=$(uniq -d found | head -n 1)
  [ -z "$twice" ] || fail "~/$list.txt has more than one line for $twice. Each file should be there once."
  # First what doesn't belong there, then what is missing.
  extra=$(sort "$list.txt" | comm -13 - found | head -n 1)
  if [ -n "$extra" ]; then
    if grep -qxF -e "$extra" "$other.txt"; then
      size=$(stat -c %s "$LEARNER_HOME/receipts/$extra" 2>/dev/null)
      fail "$extra is in ~/$list.txt, but it has ${size:-another number of} bytes. That is $([ $list = ready ] && echo more || echo less) than 1 MiB."
    fi
    if [ "$extra" = receipts ] || [ -d "$LEARNER_HOME/receipts/$extra" ]; then
      fail "~/$list.txt has a folder in it: $extra. Only the scans are wanted."
    fi
    fail "~/$list.txt has a line that isn't the path of a scan in ~/receipts: $extra"
  fi
  have=$(wc -l < found) all=$(wc -l < "$list.txt")
  ((have == all)) || fail "~/$list.txt has $have of the $all files that belong there. Missing, for example: $(sort "$list.txt" | comm -23 - found | head -n 1)"
done
pass "17 receipts can go to the tax adviser, 7 need a second scan, and none is forgotten."
