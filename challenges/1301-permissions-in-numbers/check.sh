# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME/wages" 2> /dev/null || fail "The folder ~/wages is gone. Press Reset to get it back."
cat -- 2026-*.csv total.sh 2> /dev/null | cmp -s - "$EXPECTED/wages" ||
  fail "The lists or total.sh have changed, or a file is missing. Press Reset to get them back; only their permissions need work."

right=0 problem="" script=""
while read -r letters owner name; do
  [ "$owner" = learner:accounts ] || fail "~/wages/$name should still belong to learner and the group accounts. Now it's $owner."
  case $name in
    total.sh) script=$letters ;;
    *) if [ "$letters" = "-rw-r-----" ]; then right=$((right + 1)); else problem=${problem:-"$name is $letters"}; fi ;;
  esac
done < <(stat -c '%A %U:%G %n' -- 2026-*.csv total.sh)

[ -z "$problem" ] || fail "Right so far: $right of 8 lists. ~/wages/$problem instead of -rw-r-----."
[ "$script" = "-rw-r-----" ] && fail "The lists are right, but total.sh got the same permissions. It needs x for you and the group: -rwxr-x---."
[ "$script" = "-rwxr-x---" ] || fail "All 8 lists are right. total.sh is $script and should be -rwxr-x---."
pass "All 8 lists are -rw-r-----, and total.sh is -rwxr-x---: two numbers for nine different files."
