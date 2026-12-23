# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
rc=$LEARNER_HOME/.bashrc
[ -f "$rc" ] || fail "~/.bashrc is gone. Press Reset to get it back."
given_files() { cd "$1" && cat bin/rota bin/open-orders rota.txt stock.txt 2>&1; }
[ "$(given_files "$LEARNER_HOME")" = "$(given_files "$EXPECTED")" ] ||
  fail "The programs in ~/bin, ~/rota.txt or ~/stock.txt changed. Press Reset: they are fine as they are."

lost=$(awk 'NR == FNR { now[$0] = 1; next } !($0 in now) { n++ } END { print n + 0 }' "$rc" "$EXPECTED/.bashrc")
[ "$lost" = 0 ] || fail "$lost of the earlier lines in ~/.bashrc are gone or changed. Press Reset, then add your lines below them."
problem=$(bash -n "$rc" 2>&1) || {
  problem=${problem%%$'\n'*}
  fail "Bash can't read ~/.bashrc: ${problem#*: }  Is a quote missing?"
}

# Everything that needs a new terminal in one go: starting one is slow.
# The Tab completion takes most of that time: pretend it is loaded already.
export BASH_COMPLETION_VERSINFO=0
# shellcheck disable=SC2016 # expanded by the new terminal
seen=$(in_new_terminal 'echo "started"
cd /usr
echo "ls=$(type -P ls)"
echo "orders=$(type -P open-orders)"
echo "kind=$(type -t rota)"
echo "rota=$(rota 2>&1)"
echo "low=$(type -t low)"
echo "list:"
low
echo ":end"' 2>/dev/null)
status=$? # 124 or 137: stopped by the time limit, perhaps halfway through
[[ $status != 124 && $status != 137 && $seen == *started* && $seen == *:end* ]] ||
  fail "The new terminal for this check wasn't ready in time. Press Check again."
declare -A value=()
while IFS= read -r line; do
  [[ $line == [a-z]*=* ]] && value[${line%%=*}]=${line#*=}
done <<<"$seen"

[ -n "${value[ls]-}" ] || fail "In a new terminal, even ls isn't found any more: the old list in PATH is gone. Keep it with \$PATH in ~/.bashrc."
[ -n "${value[kind]-}" ] || fail "In a new terminal, rota is still an unknown command: Bash doesn't look in ~/bin."
[ -n "${value[orders]-}" ] || fail "In a new terminal, rota works, but open-orders, the other program in ~/bin, isn't found. Add the folder to the list where Bash looks."

rota=${value[rota]-}
case $rota in
  "Night shift: Kwame, Ingrid, Yusuf") ;;
  *"not set"*) fail "In a new terminal, rota says that TEAM is not set. The program has to receive the variable, not only your shell." ;;
  *"no team called \"Night\""*) fail "In a new terminal, the team is only \"Night\". The name got cut at the space." ;;
  *) fail "In a new terminal, rota prints: ${rota:-nothing}" ;;
esac

if [ -z "${value[low]-}" ]; then
  grep -qw low "$rc" || fail "rota is ready. In a new terminal, low is still an unknown command."
  fail "rota is ready. ~/.bashrc mentions low, but in a new terminal the name isn't known. Is the whole long command inside quotes?"
fi
list=${seen#*$'list:\n'} list=${list%:end*} list=${list%$'\n'}
if [ "$list" != $'7 tea towel\n9 milk jug\n12 teapot\n21 cake stand\n33 sugar bowl' ]; then
  case $list in
    "") fail "In a new terminal, low exists but prints nothing. It should work in any folder." ;;
    100*) fail "low sorts the stock as text: 100 comes before 12. Compare the lines as numbers." ;;
    1020*) fail "low starts with the largest number. The smallest should come first." ;;
  esac
  lines=$(wc -l <<<"$list")
  ((lines != 5)) && [[ $list == "7 tea towel"* ]] && fail "low starts with the right line, but it prints $lines in all. It should be just the five smallest."
  fail "low should print the five smallest, starting with: 7 tea towel  It printed $lines lines, starting with: ${list%%$'\n'*}"
fi

shopt -s nullglob dotglob
plans=("$LEARNER_HOME"/plans/*)
weeks=0
for n in {01..26}; do [ -d "$LEARNER_HOME/plans/week-$n" ] && weeks=$((weeks + 1)); done
((weeks == 26)) || fail "The terminal is ready. In ~/plans, $weeks of the 26 week folders are there."
((${#plans[@]} == 26)) || fail "All 26 weeks are there, but ~/plans has $((${#plans[@]} - 26)) more that don't belong there. rmdir removes empty folders."
pass "Every new terminal knows your team, your programs and your short name. Welcome to the night shift."
