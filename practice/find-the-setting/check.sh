# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the path of the file into the answer box first."
right="That's the one: the other matches are comments, other names, or a file nobody reads."
# All ways to write the path become etc/...
path=${given#"$LEARNER_HOME/"} path=${path#"~/"} path=${path#./} path=${path#/}
case $path in
  etc/shop/conf.d/20-login.conf) pass "$right" ;;
  20-login.conf) fail "There are two files called 20-login.conf. Enter the path, starting with etc/." ;;
  etc/shop/conf.d/20-login.conf[!.]*) fail "Enter only the path of the file, without the line that was found." ;;
esac
[ -e "$LEARNER_HOME/$path" ] || fail "There is no file ~/$path. Enter the path, starting with etc/."
[ -f "$LEARNER_HOME/$path" ] || fail "~/$path is a folder. Which file in it?"
[[ $path = *.conf ]] || fail "The name of ~/$path doesn't end in .conf, so the programs don't read it."
grep -q session_timeout "$LEARNER_HOME/$path" || fail "~/$path says nothing about session_timeout."
fail "~/$path mentions session_timeout. Read the line once more: does it really set session_timeout, and not something else?"
