# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1

# still_running QUEUE: the worker that setup started for this queue is still there.
# One that has just been killed isn't: it keeps its name until it's cleared away, but not its command line.
# And before it gets its turn to end, the KILL is waiting: that's an odd digit in the third place from the end.
still_running() {
  local pid
  read -r pid < "$EXPECTED/$1"
  [[ $(ps -o pending=,args= -p "$pid") =~ ^[0-9a-f]*[02468ace]..\ .*/mail-worker\ $1$ ]]
}
for queue in orders newsletter; do
  still_running "$queue" || fail "The worker for the queue \"$queue\" was healthy, but it has been stopped. In the shop, that can't be undone. Here you can press Reset and try again."
done
! still_running returns || fail "The wild worker is still there, and still keeps the processor busy."

# Every new worker for the queue: its number, its state (T is paused), its terminal (0: none).
found=()
for process in /proc/[0-9]*; do
  mapfile -d "" -t args < "$process/cmdline"
  [[ ${args[0]-} == *bash && ${args[1]-} == *mail-worker && ${args[2]-} == returns ]] || continue
  read -r _ _ this_state parent _ _ this_terminal _ < "$process/stat" || continue
  read -r name < "/proc/$parent/comm"
  [ "$name" != mail-worker ] || continue        # about to become the rm of a worker
  found+=("${process#/proc/}") state=$this_state terminal=$this_terminal
done 2> /dev/null

if ((${#found[@]} == 0)); then
  last=
  [ ! -s mail-worker.log ] || last=" The last line in ~/mail-worker.log: $(tail -n 1 mail-worker.log)"
  fail "The wild worker is gone, and the healthy ones are fine. But no new worker is running for its queue.$last"
fi
((${#found[@]} == 1)) || fail "${#found[@]} new workers are running for the same queue, so customers may receive a mail twice. Stop all but one. Their numbers: ${found[*]}"
[ "$state" != T ] || fail "The new worker is only paused, so it doesn't send anything."

output=$(readlink "/proc/${found[0]}/fd/1") errors=$(readlink "/proc/${found[0]}/fd/2")
log=$LEARNER_HOME/mail-worker.log
case $output in
  "$log") ;;
  /dev/ttyS0*) fail "The new worker is running. But it prints to a terminal, and what it says is lost when that closes. Its output belongs in ~/mail-worker.log." ;;
  /dev/null) fail "The new worker is running. But everything it prints is thrown away. Its output belongs in ~/mail-worker.log." ;;
  "$LEARNER_HOME"/*) fail "The new worker is running. But its output goes into ~/${output#"$LEARNER_HOME/"}, not into ~/mail-worker.log." ;;
  *) grep -q "Working on the queue" mail-worker.log 2> /dev/null || fail "The new worker is running. But its output isn't in ~/mail-worker.log." ;;
esac
[[ $output != "$log" || $errors == "$log" ]] || fail "The new worker is running, and its normal output is in ~/mail-worker.log. But its error messages would go somewhere else."
[ "$terminal" = 0 ] || fail "The new worker is running and writes into its log. But its terminal is still open. Will it go on without? Type close-terminal to find out."
pass "The mails are going out again, and nobody has noticed anything of the other two. Well done."
