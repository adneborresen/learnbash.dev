# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given_files() { cd "$1" && cat bin/day-report bin/count-orders bin/best-seller orders.txt 2>&1; }
[ "$(given_files "$LEARNER_HOME")" = "$(given_files "$EXPECTED")" ] ||
  fail "The programs in ~/bin or ~/orders.txt changed. Press Reset: only the list in PATH needs to change."
report=$LEARNER_HOME/day-report.txt
[ -f "$report" ] || fail "There is no ~/day-report.txt yet, so day-report hasn't run."

# The report's last line shows the PATH the program was given.
orders="" best="" path=""
while IFS= read -r line; do
  case $line in
    "Orders: "*) orders=${line#*: } ;;
    "Best seller: "*) best=${line#*: } ;;
    "Programs from: "*) path=${line#*: } ;;
  esac
done < "$report"
[ -n "$path" ] || fail "~/day-report.txt isn't what day-report writes. Run day-report once more."

system=0
case :$path: in *:/usr/bin:*) [[ :$path: == *:/bin:* ]] && system=1 ;; esac
((system)) || fail "The old list in PATH is gone: day-report was only given $path  Add \$PATH at the end. Reset gives you a fresh terminal."
[ -n "$orders" ] || [ -n "$best" ] || fail "day-report ran, but it couldn't find its helpers count-orders and best-seller: ~/bin isn't in PATH."
# A folder like bin or . in the list only works from one place.
whole=0
IFS=: read -ra folders <<<"$path"
for folder in "${folders[@]}"; do
  folder=${folder/#"~"/"$LEARNER_HOME"}
  [[ $folder == /* && $folder -ef $LEARNER_HOME/bin ]] && whole=1
done
((whole)) || fail "This only works from one folder: PATH doesn't have the whole path of ~/bin. Put \$HOME/bin into the list and run day-report again."
[[ $orders == 43 && $best == *"blue mug" ]] || fail "The figures in ~/day-report.txt aren't complete. Run day-report once more."
pass "Bash found day-report, and day-report found its helpers: 43 orders, and the blue mug sells best."
