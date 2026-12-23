# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the process ID into the answer box first."
# The whole line that pgrep -a prints is fine, too.
given=${given%% *}
[[ $given =~ ^[0-9]+$ ]] || fail "Enter the process ID. It is a number."
# What that process runs, straight from Linux.
args=()
[ ! -e "/proc/$given" ] || mapfile -d "" -t args < "/proc/$given/cmdline"
case ${args[*]} in
  *"/stock-sync --branch lisbon") pass "$given is the stock-sync for Lisbon. Now Nuno can stop it and no other." ;;
  *"/stock-sync-demo --branch lisbon") fail "Process $given works with figures for Lisbon, but look at the name of the program: it is stock-sync-demo." ;;
  *"/price-tags --branch lisbon") fail "Process $given works for Lisbon, but it prints the price tags. Look for the stock-sync." ;;
  *"/stock-sync --branch oslo") fail "Process $given is a stock-sync, but the one for Oslo." ;;
  *"/stock-sync --branch riga") fail "Process $given is a stock-sync, but the one for Riga." ;;
esac
[ -e "/proc/$given" ] || fail "There is no process $given now. Copy the number exactly as pgrep prints it."
fail "Process $given isn't a stock-sync.${args[0]:+ It runs ${args[0]}.}"
