# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/twins.txt
diff -r "$LEARNER_HOME/documents" "$EXPECTED/documents" > /dev/null || fail "Something in ~/documents has changed. Press Reset to get it back: only the list is wanted."
[ -e "$file" ] || fail "There is no ~/twins.txt yet."
[ -f "$file" ] || fail "~/twins.txt should be a file."
[ -s "$file" ] || fail "~/twins.txt is empty. Was there an error message in the terminal?"

declare -A group_of seen
while read -r group path; do group_of[$path]=$group; done < "$EXPECTED/groups"
groups=""
while IFS= read -r line || [ -n "$line" ]; do
  [ -n "$line" ] || continue
  # All ways to write a path become documents/...
  path=${line#"$LEARNER_HOME/"} path=${path#"~/"} path=${path#./}
  [ -f "$EXPECTED/documents/${path#documents/}" ] || fail "Every line should be only the path of a file. There is no file called: $line"
  path=documents/${path#documents/}
  [ -n "${group_of[$path]-}" ] || fail "No other file has exactly the same contents as this one: $path"
  [ -z "${seen[$path]-}" ] || fail "This file is in the list more than once: $path"
  seen[$path]=1
  [[ $groups = *"${group_of[$path]}" ]] || groups+=${group_of[$path]}
done < "$file"
for path in "${!group_of[@]}"; do [ -n "${seen[$path]-}" ] || missing=$path; done
[ -z "${missing-}" ] || fail "~/twins.txt has ${#seen[@]} of the ${#group_of[@]} files that exist more than once. Missing, for example: $missing"
[ "${#groups}" = 3 ] || fail "The right files are in the list. Those with the same contents should stand directly below each other."
pass "Seven files, three different contents. Now somebody can decide which ones may go."
