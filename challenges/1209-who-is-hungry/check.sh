# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the name of the program into the answer box first."
# A process ID is fine, too, and so is the name with its folder.
if [[ $given =~ ^[0-9]+$ ]]; then
  { read -r given < "/proc/$given/comm"; } 2> /dev/null || fail "There is no process $given now. Enter the name of the program."
fi
case ${given##*/} in
  *+) fail "The + means that top has cut the name off, as the screen is too narrow. ps aux | grep, with the part you can read, shows it in full." ;;
  price-import) pass "price-import has kept the processor busy all morning. The search had nothing to do with it." ;;
  search-index) fail "search-index uses the most memory, but hardly any processor time. Look at the other column, or sort by it." ;;
  chat-server) fail "chat-server only waits for customers. It hardly uses the processor." ;;
  mail-queue) fail "mail-queue does use the processor a little. Another program needs several times as much." ;;
  ps | top | head | grep | sort | bash | -bash) fail "${given##*/} belongs to you: it is one of the commands you are looking with. Which program of the shop is the busiest?" ;;
  nice) fail "nice isn't a program of the shop. It only started one." ;;
esac
fail "Enter the name of the program that uses the most processor time, as it stands in the last column of the list, without its folder."
