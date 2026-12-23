# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
list=$LEARNER_HOME/addresses.txt
[ -f "$list" ] || fail "There is no ~/addresses.txt yet."
[ -s "$list" ] || fail "~/addresses.txt is empty. Try the command without the arrow first, and look for error messages."

# Extra files don't matter, but every sheet should still be there as it was.
if (cd "$EXPECTED" && diff -rq sign-ups "$LEARNER_HOME/sign-ups" 2>&1) | grep -qv "^Only in $LEARNER_HOME/"; then
  fail "A sheet in ~/sign-ups has another name or other contents than before. They should stay as they are. Press Reset to get them back."
fi

sort "$list" > "$EXPECTED/found"
sort -u "$list" > "$EXPECTED/once"
missing=$(comm -13 "$EXPECTED/once" "$EXPECTED/addresses.txt" | wc -l)
strange=$(comm -23 "$EXPECTED/once" "$EXPECTED/addresses.txt" | head -n 1)
case $strange in
  '') ;;
  "Stall 14"* | "Rent:"*)
    fail "~/addresses.txt has a line that isn't in any sheet: \"$strange\". It comes from ~/market.txt, because the name Leeds market.txt was split at the space." ;;
  *.txt) fail "~/addresses.txt has names of files in it, such as $strange. It should have the addresses from inside the files." ;;
  *) fail "~/addresses.txt has a line that isn't an address from the sheets: \"$strange\"" ;;
esac
((missing == 0)) || fail "~/addresses.txt has $((31 - missing)) of the 31 addresses. Those in the folders are easily forgotten, and those with a space or an apostrophe in their name are easily lost."
twice=$(uniq -d "$EXPECTED/found" | head -n 1)
[ -z "$twice" ] || fail "All addresses are there, but some more than once, for example $twice. Each person should get one newsletter."
pass "31 people from 11 sheets, and nobody gets the newsletter twice."
