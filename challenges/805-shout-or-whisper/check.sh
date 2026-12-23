# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged aprons/s.txt aprons/m.txt aprons/l.txt aprons/xl.txt ||
  fail "A file in ~/aprons has a new name or other contents. Press Reset to get them back; only ~/apron.sh needs a change."
need_script apron.sh executable

# One run for all sizes: every output ends with a line "@".
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='for s in xl XL Xl xL; do ./apron.sh $s 2>&1; echo @; done' seconds=20 run_script apron.sh xXs
says=$out$'\n'
for size in xl XL Xl xL; do
  said=${says%%@*} said=${said%$'\n'} says=${says#*@$'\n'} title=${said%%$'\n'*}
  [ "$said" != $'Size XL\nChest 124 cm, length 92 cm' ] || continue
  [[ $title != "No apron"* ]] || fail "./apron.sh $size doesn't find the apron, although there is a file ~/aprons/xl.txt. It says: $title"
  [ "$title" = "Size XL" ] || fail "The first line of ./apron.sh $size should be: Size XL  It is: ${title:-empty}"
  fail "Below the size, ./apron.sh $size should print the text of ~/aprons/xl.txt. It printed: ${said#"$title"}"
done
[ -z "${says%$'\n'}" ] || fail "There is no apron in size XXS. ./apron.sh xXs should print nothing on the normal output. It printed: ${says%%$'\n'*}"
[ "$err" = "No apron in size XXS" ] || fail "There is no such apron. For ./apron.sh xXs the error output should say: No apron in size XXS  It says: ${err:-nothing}"
[ "$status" = 1 ] || fail "There is no apron in size XXS, so ./apron.sh xXs should end with exit status 1. It ended with $status."
pass "Typed in any way, the size finds its apron."
