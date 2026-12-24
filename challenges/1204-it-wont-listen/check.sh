# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
# still_running SUPPLIER: the process that setup started is still there.
# One that has just been killed isn't: it keeps its name until it's cleared away, but not its command line.
# And before it gets its turn to end, the KILL is waiting: that's an odd digit in the third place from the end.
still_running() {
  local pid
  read -r pid < "$EXPECTED/$1"
  [[ $(ps -o pending=,args= -p "$pid") =~ ^[0-9a-f]*[02468ace]..\ .*/photo-resize\ $1$ ]]
}
reset="Press Reset to get everything back"
cd "$LEARNER_HOME/photos" || fail "The folder ~/photos is gone. $reset."
if ! still_running lund; then
  still_running rossi && fail "photo-resize for Lund isn't running any more, but that was the healthy one. $reset, and read the end of the line before you take the number."
  fail "Both photo-resize processes are gone, also the one for Lund, which was working. $reset, and end only the one for Rossi."
fi
[ -e lund/resize.lock ] || fail "The lock file of Lund is gone, but photo-resize is still working in that folder. $reset, and remove only the one of Rossi."
for picture in lund/{lamp-small,lamp-large,shelf} rossi/{sofa-red,sofa-blue,armchair,footstool}; do
  [ -s "$picture.jpg" ] || fail "The picture ~/photos/$picture.jpg is gone. $reset, and remove only the lock file."
done

# Any process for Rossi, also one that was started again in the meantime.
pid=$(pgrep -o -f '/photo-resize rossi$')
if [ -n "$pid" ]; then
  [ -e rossi/resize.lock ] || fail "The lock file is gone, but photo-resize for Rossi is still running, as process $pid."
  fail "photo-resize for Rossi is still running, as process $pid. If you have asked it to stop, it didn't listen."
fi
[ ! -e rossi/resize.lock ] || fail "The process for Rossi is gone. It had no chance to tidy up: ~/photos/rossi/resize.lock is still there, and nobody can start the program again."
pass "The stuck one is gone, with everything it left behind. The one for Lund didn't notice."
