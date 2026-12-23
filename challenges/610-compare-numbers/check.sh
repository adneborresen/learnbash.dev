# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script parcel.sh executable

# One run for all weights: every output ends with a line "@".
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -f 20; for n in 25 9 100 21 20; do ./parcel.sh "$n"; echo @; done' seconds=8 run_script parcel.sh 3
says=$out complaint=${err%%$'\n'*}
[ ! -e "$sandbox/20" ] || fail "The script made a file called 20. In single brackets, > is a redirection, not a comparison."
for test in "25:two people:" "9:one person: 9 is less than 20." "100:two people:" "21:two people: Only up to 20 kg is for one person." "20:one person: The limit of 20 kg is still for one person." "3:one person:"; do
  IFS=: read -r weight people note <<<"$test"
  said=${says%%@*} said=${said%$'\n'} says=${says#*@$'\n'}
  [ "$said" = "$weight kg: $people" ] || {
    [ -z "$complaint" ] || note="  Bash says: ${complaint#*parcel.sh: }"
    fail "./parcel.sh $weight should print: $weight kg: $people  It printed: ${said:-nothing}${note:+ $note}"
  }
done
pass "Right for light, heavy and exactly 20 kg: the script compares numbers now."
