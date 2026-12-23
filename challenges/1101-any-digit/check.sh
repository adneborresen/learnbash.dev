# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the number plate into the answer box first."
given=${given##*[[:space:]]} # a whole line of the log is fine too
given=${given^^}
[ "$given" = KV48TR ] && pass "KV48TR, late in the evening. Its insurance will hear from the shop."
[[ $given =~ ^[A-Z0-9]{6}$ ]] || fail "Enter one number plate. Here it has six characters, for example MB27XK."
grep -q " $given\$" "$LEARNER_HOME/gate.log" 2>/dev/null || fail "$given isn't in the gate log. Is it a typing mistake?"
[[ $given == KV* ]] || fail "$given doesn't begin with KV."
[[ $given == *R ]] || fail "$given doesn't end with an R."
[[ ${given:2:1} == [0-9] ]] || fail "$given has the letter ${given:2:1} after KV. The neighbour is sure that there were two digits."
fail "$given has the letter ${given:3:1} in fourth place. The neighbour is sure that there were two digits after KV."
