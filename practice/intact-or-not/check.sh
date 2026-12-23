# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the name of the damaged file into the answer box first."
name=${given##*/}
case $name in
  photos.part07) pass "photos.part07 it is. The photographer only has to send that one again." ;;
  photos.part07:*) fail "That's the right line. Enter only the name of the file." ;;
  photos.part0[1-9] | photos.part1[0-2]) fail "$name is intact: its checksum is the one in the list." ;;
esac
fail "Enter the name of one of the twelve parts, for example photos.part00."
