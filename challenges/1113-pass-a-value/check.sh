# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged deliveries.txt || fail "~/deliveries.txt has changed. Press Reset to get it back; only ~/stops.sh needs a change."
need_script stops.sh executable

# One run for all towns, because every run takes time on a phone.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='mkdir ~/.towns
  for town in Leeds York Newport "Milton Keynes" "Newport Pagnell"; do ./stops.sh "$town" > ~/.towns/"$town.out" 2> ~/.towns/"$town.err"; done
  (cd ~/.towns && grep "" *.out *.err); echo @Oslo' \
  seconds=10 run_script stops.sh Oslo

for town in Leeds York Newport "Milton Keynes" "Newport Pagnell"; do
  command="./stops.sh $town"
  [[ $town != *" "* ]] || command="./stops.sh \"$town\""
  mapfile -t want < <(awk -F ';' -v town="$town" '$3 == town' "$EXPECTED/deliveries.txt")
  got=() complaint=""
  while IFS= read -r line; do
    case $line in
      "$town.out:"*) got+=("${line#*:}") ;;
      "$town.err:"*) complaint=${complaint:-${line#*:}} ;;
    esac
  done <<<"$out"
  [ "${got[*]}" != "${want[*]}" ] || continue
  if ((${#got[@]} == 0)); then
    [ -z "$complaint" ] || fail "$command printed no deliveries, but an error message: $complaint"
    fail "$command printed nothing. There are ${#want[@]} deliveries for $town."
  fi
  for line in "${got[@]}"; do
    grep -qxF -- "$line" "$EXPECTED/deliveries.txt" || fail "$command should print complete lines of ~/deliveries.txt. It printed: $line"
    [[ $line == *";$town;"* ]] || fail "$command also printed a line for another town: $line"
  done
  fail "$command should print each of the ${#want[@]} lines for $town once, in the order of the file. It printed ${#got[@]}."
done
rest=${out#*@Oslo}
[ -z "$rest" ] || fail "There are no deliveries for Oslo, so ./stops.sh Oslo should print nothing. It printed: ${rest#$'\n'}"
pass "Every driver gets the right sheet, whatever the town is called."
