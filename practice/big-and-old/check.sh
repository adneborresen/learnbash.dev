# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/clean-up.txt expected=$EXPECTED/clean-up.txt
[ "$(find "$LEARNER_HOME/share" -type f | wc -l)" = 11 ] || fail "A file is missing in ~/share. Press Reset to get it back: this time only the list is wanted."
[ -e "$file" ] || fail "There is no ~/clean-up.txt yet."
[ -f "$file" ] || fail "~/clean-up.txt should be a file."
[ -s "$file" ] || fail "~/clean-up.txt is empty. Was there an error message in the terminal?"

# All ways to write a path become share/...
list=$(sed -E 's|^[[:space:]]*([0-9]+)[[:space:]]+|\1 |; s|^([0-9]+ )?(/home/learner/\|~/\|\./)|\1|; s|[[:space:]]+$||' "$file")
[ "$list" != "$(<"$expected")" ] || pass "Five files, the largest first. Now everybody can have a look."

line=$(grep -m 1 -vE '^[0-9]+ share/' <<<"$list") &&
  fail "Every line should be a size in bytes, a space and a path such as share/films/party.mp4. This one isn't: ${line:-an empty line}"
declare -A size_of
while read -r size path; do size_of[$path]=$size; done < "$expected"
while read -r size path; do
  if [ -z "${size_of[$path]-}" ]; then
    [ -f "$LEARNER_HOME/$path" ] || fail "There is no file ~/$path"
    [ "$(stat -c %s "$LEARNER_HOME/$path")" -gt 1048576 ] || fail "This file isn't larger than 1 MB: $path"
    fail "This file was changed in the last 30 days: $path"
  fi
  [ "$size" = "${size_of[$path]}" ] || fail "The size of $path in bytes is another one. Your list says $size."
done <<<"$list"
found=$(sort -u <<<"$list" | grep -c .)
[ "$found" = 5 ] || fail "~/clean-up.txt has $found of the 5 files that are larger than 1 MB and older than 30 days. Missing, for example: $(grep -vxFf <(printf '%s\n' "$list") "$expected" | head -n 1 | cut -d ' ' -f 2-)"
[ "$(grep -c . <<<"$list")" = 5 ] || fail "A file is in the list more than once."
fail "The five files are right, but the largest should come first, then the next largest, and so on. The first line is: $(head -n 1 <<<"$list")"
