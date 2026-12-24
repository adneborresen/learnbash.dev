# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd /srv/shop || fail "The folder /srv/shop is gone. Press Reset to get it back."
declare -A now
while read -r owner name; do now[$name]=$owner; done < <(find . -printf '%u:%g %p\n')
left=0
while read -r owner name; do
  path=/srv/shop${name#.} is=${now[$name]-}
  [ -n "$is" ] || fail "$path is gone. Press Reset to get it back."
  [ "${is#*:}" = "${owner#*:}" ] || fail "The group of $path is ${is#*:} now. It should have stayed ${owner#*:}. Press Reset to start again."
  [ "$is" != "$owner" ] || continue
  case ${owner%:*} in
    priya) left=$((left + 1)) example="$path belongs to ${is%:*}" ;;
    *) fail "$path belonged to ${owner%:*}, but now it belongs to ${is%:*}. Press Reset to start again." ;;
  esac
done < "$EXPECTED/owners"
[ "$left" = 0 ] || fail "$left of the 9 files and folders Jonas left behind don't belong to priya yet, for example: $example"
pass "Everything Jonas left behind belongs to Priya now, and nothing else has changed."
