# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the option into the answer box first."
# Accept "grep -B 2 ERROR", "-B NUM", "--before-context=NUM" and "B" too.
given=${given#grep }
given=${given%%[[:space:]=]*}
given=${given%[0-9]}
case $given in
  -B | B | --before-context | before-context) pass "-B it is. grep -B 2 ERROR ~/night.log shows why: the backup disk was too small." ;;
  -b | b) fail "Capital and small letters are different options. The small one prints positions in the file." ;;
  -A | A | --after-context | after-context) fail "$given is its neighbour: it prints the lines after a match. Read the one next to it." ;;
  -C | C | --context) fail "$given prints lines on both sides of a match. There is an option for only the lines before it." ;;
  -*) fail "$given does something else. In man grep, look under the heading Context Line Control." ;;
esac
fail "Enter just the option, for example -x"
