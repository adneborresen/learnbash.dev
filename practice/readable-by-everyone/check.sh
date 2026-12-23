# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME/servers" || fail "The folder ~/servers is gone. Press Reset to get it back."
declare -A now shown
while read -r numbers letters name; do
  name=${name#./}
  now[$name]=$numbers shown[$name]=$letters
done < <(find . -printf '%m %M %p\n')
open=0
while read -r wanted name; do
  is=${now[$name]-}
  [ -n "$is" ] || fail "~/servers/$name is gone. Press Reset to get it back."
  [ "$is" != "$wanted" ] || continue
  if [ "$name" = . ]; then
    fail "The folder ~/servers itself should keep its permissions, but now it has ${shown[.]}. Press Reset to start again."
  elif [[ $name != *.key || -d $name ]]; then
    fail "~/servers/$name isn't a private key, but its permissions have changed to ${shown[$name]}. Press Reset to start again."
  elif [ "$wanted" != 600 ]; then
    fail "Others couldn't read ~/servers/$name, so it should have kept its permissions. Now it has ${shown[$name]}. Press Reset to start again."
  elif ((0$is & 4)); then
    open=$((open + 1)) example=$name
  else
    half="Others can't read ~/servers/$name any more, but its permissions are ${shown[$name]}. They should be -rw-------."
  fi
done < "$EXPECTED/permissions"
[ "$open" = 0 ] || fail "Others can still read $open of the 5 open keys, for example ~/servers/$example"
[ -z "${half-}" ] || fail "$half"
pass "Five keys are locked now, and everything else has the permissions it had."
