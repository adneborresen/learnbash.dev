# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged customs/no.txt customs/ch.txt customs/gb.txt ||
  fail "A file in ~/customs has a new name or other contents. Press Reset to get them back; only ~/customs.sh needs a change."
need_script customs.sh executable

# One run for all codes: every output ends with a line "@".
prepare='for c in ch CH Ch cH; do ./customs.sh $c 2>&1; echo @; done' seconds=8 run_script customs.sh fR
says=$out$'\n'
note=$'Customs note for CH\nValue in francs. Write the weight of every item.'
for code in ch CH Ch cH; do
  said=${says%%@*} said=${said%$'\n'} says=${says#*@$'\n'} title=${said%%$'\n'*}
  [ "$said" != "$note" ] || continue
  [[ $title != "No note for"* ]] || fail "./customs.sh $code doesn't find the note, although there is a file ~/customs/ch.txt. It says: $title"
  [ "$title" = "Customs note for CH" ] || fail "The title of ./customs.sh $code should be: Customs note for CH  It is: ${title:-empty}"
  fail "Below the title, ./customs.sh $code should print the text of ~/customs/ch.txt. It printed: ${said#"$title"}"
done
[ -z "${says%$'\n'}" ] || fail "There is no note for France. ./customs.sh fR should print nothing on the normal output. It printed: ${says%%$'\n'*}"
[ "$err" = "No note for FR" ] || fail "There is no note for France. For ./customs.sh fR the error output should say: No note for FR  It says: ${err:-nothing}"
[ "$status" = 1 ] || fail "There is no note for France, so ./customs.sh fR should end with exit status 1. It ended with $status."
pass "Typed in any way, the code finds its note."
