# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script article.sh executable

# One run for all numbers. Each gives its exit status, its output, a line "@",
# its error output and a line "@". The last run is ./article.sh "".
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='for n in TEA7031OAK RUG0088RED TEA7031OA TEA7031OAKS; do
    ./article.sh "$n" > .out 2> .err
    printf "%s\n%s\n@\n%s\n@\n" "$?" "$(< .out)" "$(< .err)"
  done' seconds=20 run_script article.sh ""
empty=$status empty_err=$err says=$out$'\n'
next() {
  status=${says%%$'\n'*} says=${says#*$'\n'}
  out=${says%%@*} says=${says#*@$'\n'} err=${says%%@*} says=${says#*@$'\n'}
  out=${out%$'\n'} err=${err%$'\n'}
}
good() { # good NUMBER MAKER PRODUCT COLOUR
  local i got want=("Maker: $2" "Product: $3" "Colour: $4")
  next
  mapfile -t got <<<"$out"
  for i in 0 1 2; do
    [ "${got[i]-}" = "${want[i]}" ] ||
      fail "For ./article.sh $1, line $((i + 1)) should be: ${want[i]}  It is: ${got[i]:-empty}${err:+  The error output says: ${err%%$'\n'*}}"
  done
  [ "${#got[@]}" = 3 ] || fail "./article.sh $1 should print three lines. After them came: ${got[3]:-an empty line}"
  [ "$status" = 0 ] || fail "$1 is a complete number, but the script ends with exit status $status instead of 0."
}
bad() { # bad NUMBER LENGTH
  local message="Not an article number: $1 ($2 characters)"
  next
  [ -z "$out" ] || fail "$1 has $2 characters, so there should be nothing on the normal output. The script printed: ${out%%$'\n'*}"
  [ "$err" = "$message" ] || fail "For $1, the error output should say: $message  It says: ${err:-nothing}"
  [ "$status" = 1 ] || fail "$1 isn't a complete number, so the exit status should be 1. It was $status."
}
good TEA7031OAK TEA 7031 OAK
good RUG0088RED RUG 0088 RED
bad TEA7031OA 9
bad TEA7031OAKS 11
if [ "$empty" != 1 ] || [ -z "$empty_err" ] || [ -n "${says%$'\n'}" ]; then
  fail "An empty number has 0 characters. ./article.sh \"\" should report that on the error output and end with exit status 1."
fi
pass "Three clean parts from a complete number, and a clear message for an incomplete one."
