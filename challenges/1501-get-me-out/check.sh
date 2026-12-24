# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
if vi=$(pgrep -o -x vi); then
  [[ $(ps -o stat= -p "$vi") == T* ]] && fail "vi isn't closed, only paused in the background. fg brings it back, and then you can leave it."
  fail "vi is still open. The program can only tell you the number when the editor is closed."
fi
[ -e "$LEARNER_HOME/notice.txt" ] || fail "~/notice.txt is gone. Press Reset to get it back."
unchanged notice.txt || fail "You are out of vi, but ~/notice.txt has changed: what was typed there has been saved. Press Reset, and leave without saving this time."
given=$(number_answer) || fail "$given"
[ "$given" = 1682 ] && pass "Version 1682 is online, and the notice is as it was."
[ "$given" = 7653 ] && fail "7653 is the number of a notice with an empty line in it. Run the program again and leave the editor without saving."
fail "$given isn't the version that is online. The number is in the last line that the program prints, once the editor is closed."
