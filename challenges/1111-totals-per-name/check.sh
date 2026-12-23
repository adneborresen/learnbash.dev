# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/cups.txt wanted=$EXPECTED/cups.txt
unchanged coffee.txt || fail "~/coffee.txt has changed. Press Reset to get it back, and save the totals as ~/cups.txt."
[ -e "$file" ] || fail "There is no ~/cups.txt yet."
[ -f "$file" ] || fail "~/cups.txt should be a file."
[ -s "$file" ] || fail "~/cups.txt is empty. Try the command without the arrow first, and look for error messages."

declare -A cups times seen
while read -r _ _ name n; do
  ((cups[$name] += n, times[$name]++, all += n))
done < "$EXPECTED/coffee.txt"

ordered=yes last="" count=0
while read -r name n rest || [ -n "$name" ]; do
  [ -n "$name" ] || fail "~/cups.txt has an empty line in it."
  [[ $name != "$all" || -n $n ]] || fail "$all is the number of cups for the whole team. Each person should have a total of their own."
  [[ $name =~ ^[0-9]+$ && -n $n ]] && fail "This line has the number first: \"$name $n\". It should be the name, a space and then the total."
  [ -n "${cups[$name]-}" ] || fail "Each line should have a name from the list and a number. This one is different: \"$name${n:+ $n}\""
  [[ -n $n && -z $rest ]] || fail "The line for $name should have the name and one number. It is: \"$name${n:+ $n}${rest:+ $rest}\""
  [ -z "${seen[$name]-}" ] || fail "$name is in ~/cups.txt more than once. Each person should have one line with the total."
  if [ "$n" != "${cups[$name]}" ]; then
    [ "$n" = "${times[$name]}" ] && fail "$n is how often $name wrote something down. But on some of those lines there is more than one cup: it should be ${cups[$name]}."
    fail "$name had ${cups[$name]} cups in November. ~/cups.txt says $n."
  fi
  seen[$name]=yes
  [[ $last < $name ]] || ordered=no
  last=$name count=$((count + 1))
done < "$file"

((count == ${#cups[@]})) || {
  for name in "${!cups[@]}"; do [ -n "${seen[$name]-}" ] || missing=$name; done
  fail "~/cups.txt has $count of the ${#cups[@]} people. $missing, for one, is missing."
}
[ "$ordered" = yes ] || fail "All totals are right. Now put the names in alphabetical order."
pass "$all cups, each with somebody to pay for it. Kaito can go round with the tin."
