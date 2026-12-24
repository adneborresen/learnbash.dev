# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME/projects" 2> /dev/null || fail "The folder ~/projects itself is gone. Press Reset to get it back."
now=$(find . -printf '%y %p\n' | sed 's| \./| |' | sort)
wanted=$(<"$EXPECTED/tree")
missing=$(grep -vxFf <(printf '%s\n' "$now") <<<"$wanted" | sort -r | head -n 1)
case $missing in
  "") ;;
  "d "*) fail "The folder ~/projects/${missing#* } is gone, but there was a file in it. Press Reset to get it back." ;;
  *) fail "The file ~/projects/${missing#* } is gone. Only folders should disappear. Press Reset to get it back." ;;
esac
# A new file, such as a list of the folders, does no harm.
left=$(grep '^d' <<<"$now" | grep -vxFf "$EXPECTED/tree")
[ -n "$left" ] || pass "Fourteen empty folders are gone, and every file is still there."
fail "Folders without a file in them that are still there: $(grep -c . <<<"$left"), for example ~/projects/$(head -n 1 <<<"${left#* }")"
