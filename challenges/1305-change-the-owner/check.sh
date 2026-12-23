# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd /srv || exit 1
[ -d labels ] || fail "The folder /srv/labels is gone. Press Reset to get it back."
# Files that were added, a test for example, only need the right owner and group like the rest.
diff -r "$EXPECTED/labels" labels 2>&1 | grep -qv '^Only in labels[/:]' && fail "The drawings in /srv/labels have changed, or a file is missing. Press Reset; only the owner and the group need a change."

all=0 right=0 problem="" problem_group="" elsewhere=""
while IFS='|' read -r user group path; do
  case $path in
    labels*)
      all=$((all + 1))
      if [ "$user" != ikram ]; then problem=${problem:-"/srv/$path belongs to $user:$group"}
      elif [ "$group" != printing ]; then problem_group=${problem_group:-"/srv/$path belongs to $user:$group"}
      else right=$((right + 1)); fi ;;
    *) [ "$user:$group" = root:root ] || elsewhere=${elsewhere:-"/srv/$path belongs to $user:$group now"} ;;
  esac
done < <(find labels invoices -printf '%u|%g|%p\n')
[ -z "$elsewhere" ] || fail "$elsewhere. It should still be root's: only /srv/labels was meant."
[ -z "$problem" ] || fail "Right so far: $right of $all files and folders. $problem."
[ -z "$problem_group" ] || fail "Ikram owns everything now, but the printer reads as a member of the group printing, and $problem_group."

[ -z "$(find labels -printf '%m %p\n' | sort | comm -13 - "$EXPECTED/permissions")" ] ||
  fail "All $all files and folders have the right owner and group, but permissions have changed. Press Reset and use only chown: the permissions were right."
pass "All $all files and folders belong to ikram:printing. Ikram can draw, and the printer prints."
