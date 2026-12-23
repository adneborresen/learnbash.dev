# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
unchanged upload-photos.sh || fail "~/upload-photos.sh has changed. Press Reset to get it back; it doesn't need a change."

# Every process that carries out the script: its number, its state (T is paused), its terminal (0: none).
found=()
for process in /proc/[0-9]*; do
  mapfile -d "" -t args < "$process/cmdline"
  [[ ${args[0]-} == *bash && ${args[1]-} == *upload-photos.sh ]] || continue
  read -r _ _ state _ _ _ terminal _ < "$process/stat" || continue
  found+=("${process#/proc/}")
done 2> /dev/null

if ((${#found[@]} == 0)); then
  [ -e upload.log ] || fail "~/upload-photos.sh isn't running."
  last=$(tail -n 1 upload.log)
  fail "~/upload-photos.sh isn't running any more. The last line in its log: ${last:-(empty)}  If you have closed the terminal, it ended with it."
fi
((${#found[@]} == 1)) || fail "~/upload-photos.sh is running ${#found[@]} times, so photos are uploaded more than once. Stop all but one with kill. Their numbers: ${found[*]}"

output=$(readlink "/proc/${found[0]}/fd/1")
where="~/${output#"$LEARNER_HOME/"}"
if [ "$terminal" != 0 ]; then
  [ "$state" != T ] || fail "~/upload-photos.sh is only paused, so no photos are uploaded."
  [[ $output != /dev/ttyS0 ]] || fail "~/upload-photos.sh is running, but it prints on your screen. When the terminal closes, that is lost. Its output belongs in ~/upload.log."
  # 1088 is ttyS0. Anything else is a terminal that a program has made, such as tmux.
  [ "$terminal" = 1088 ] || fail "~/upload-photos.sh is running in a terminal of its own, such as a window of tmux, and that one is still open. It is a good way, too. But here, start it so that it needs no terminal at all."
  fail "~/upload-photos.sh is running, but its terminal is still open. Will it survive without? Type close-terminal to find out."
fi
case $output in
  "$LEARNER_HOME/upload.log") ;;
  /dev/ttyS0*) fail "~/upload-photos.sh has survived. But it still prints to the terminal that is closed, so nobody can see what it says. Its output belongs in ~/upload.log." ;;
  /dev/null) fail "~/upload-photos.sh has survived. But everything it prints is thrown away, and nobody can see how far it is. Its output belongs in ~/upload.log." ;;
  "$LEARNER_HOME"/*) fail "~/upload-photos.sh has survived. But its output goes into $where, not into ~/upload.log." ;;
  *) grep -q "Uploading 1400 photos" upload.log 2> /dev/null || fail "~/upload-photos.sh has survived. But its output isn't in ~/upload.log." ;;
esac
pass "The terminal is closed, and the upload goes on. Now you can go home, too."
