# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME/projects" 2> /dev/null || fail "The folder ~/projects itself is gone. Press Reset to get it back."
now=$(find . -printf '%y %p\n' | sed 's| \./| |' | sort)
expected=$(<"$EXPECTED/tree")
[ "$now" != "$expected" ] || pass "Fourteen empty folders are gone, and every file is still there."

missing=$(grep -vxFf <(printf '%s\n' "$now") <<<"$expected" | sort -r | head -n 1)
case $missing in
  "") ;;
  "d "*) fail "The folder ~/projects/${missing#* } is gone, but there was a file in it. Press Reset to get it back." ;;
  *) fail "The file ~/projects/${missing#* } is gone. Only folders should disappear. Press Reset to get it back." ;;
esac
extra=$(grep -vxFf "$EXPECTED/tree" <<<"$now")
fail "There are still $(grep -c . <<<"$extra") folders without a file in them, for example ~/projects/$(head -n 1 <<<"${extra#* }")"
