# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
rc=$LEARNER_HOME/.bashrc
folder=$LEARNER_HOME/shop/warehouse/deliveries/incoming
[ -d "$folder" ] || fail "The folder ~/shop/warehouse/deliveries/incoming is gone. Press Reset to get it back."
[ -f "$rc" ] || fail "~/.bashrc is gone. Press Reset to get it back."
cmp -s "$rc" "$EXPECTED/.bashrc" && fail "~/.bashrc is still as it was, so a new terminal doesn't know incoming. Add your line to that file."

# Every line that was in the file before is still there.
lost=$(awk 'NR == FNR { now[$0] = 1; next } !($0 in now) { n++ } END { print n + 0 }' "$rc" "$EXPECTED/.bashrc")
[ "$lost" = 0 ] || fail "$lost of the earlier lines in ~/.bashrc are gone or changed. Press Reset, then add your line at the end with nano or >>"

problem=$(bash -n "$rc" 2>&1) || {
  problem=${problem%%$'\n'*}
  fail "Bash can't read ~/.bashrc: ${problem#*: }  Is a quote missing?"
}

# The Tab completion takes most of a new shell's start: pretend it is loaded already.
export BASH_COMPLETION_VERSINFO=0
# shellcheck disable=SC2016 # expanded by the new terminal
seen=$(in_new_terminal 'echo "kind=$(type -t incoming)"
alias incoming
echo "started"
cd /
incoming
echo "place=$PWD"' 2>/dev/null)
status=$? # 124 or 137: stopped by the time limit
[[ $status != 124 && $status != 137 && $seen == *started* ]] || fail "The new terminal for this check didn't start in time. Press Check again."
kind=${seen#*kind=} kind=${kind%%$'\n'*}
place=""
[[ $seen == *place=* ]] && place=${seen##*place=} place=${place%%$'\n'*}

if [ -z "$kind" ]; then
  grep -q incoming "$rc" || fail "~/.bashrc has changed, but it doesn't mention incoming yet."
  fail "~/.bashrc mentions incoming, but in a new terminal the name isn't known. Look at your line: alias NAME='COMMAND'"
fi
[ "$place" = "$folder" ] && pass "One word, in every new terminal, and all earlier settings are still there."
means=""
[[ $seen == *"alias incoming="* ]] && means=${seen#*alias incoming=} means=${means%%$'\n'*}
[ "$means" = "'cd'" ] && fail "In a new terminal, incoming only stands for cd. The rest got lost: in ~/.bashrc, the whole long command needs quotes around it."
[[ $means == *"cd shop/"* || $means == *"cd ./shop/"* ]] && fail "In a new terminal, incoming works from the home folder only. Start the path with ~/ and it works from anywhere."
fail "In a new terminal, incoming doesn't lead to the folder. It stands for: ${means:-something else}"
