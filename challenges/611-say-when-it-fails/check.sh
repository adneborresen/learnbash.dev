# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged prices.txt invoice.sh || fail "~/prices.txt or ~/invoice.sh has changed. Press Reset to get them back; only ~/price.sh needs a change."
need_script price.sh executable

# First a product without a price, in the same copy of the home folder. Its error
# output goes through a pipe, so that a script can also write to /dev/stderr.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -f 2; message=$(./price.sh sofa 2>&1 > .out); echo $? > .status; echo "$message" > .err' seconds=10 run_script price.sh kettle
sofa=$(cat "$sandbox/.out") message=$(cat "$sandbox/.err") sofa_status=$(cat "$sandbox/.status")
case $sofa in
  "") ;;
  *"No price for sofa"*) fail "./price.sh sofa still prints its message on the normal output, so it would end up in the invoice." ;;
  *) fail "./price.sh sofa should print nothing on the normal output. It printed: ${sofa%%$'\n'*}" ;;
esac
[ ! -e "$sandbox/2" ] || fail "The message went into a file called 2. For the error output it is >&2, with the &."
[ -n "$message" ] || fail "./price.sh sofa says nothing at all. The message should appear on the error output, before the script ends."
[[ $message == *"No price for sofa"* ]] || fail "The error output of ./price.sh sofa should say: No price for sofa  It says: ${message%%$'\n'*}"
[ "$sofa_status" != 0 ] || fail "The message goes to the right place, but ./price.sh sofa still ends with exit status 0, which means success."
[ "$sofa_status" = 1 ] || fail "./price.sh sofa should end with exit status 1. It ended with $sofa_status."

[ "$out" = 39.00 ] || fail "./price.sh kettle should still print 39.00. It printed: ${out:-nothing}${err:+  On the error output: ${err%%$'\n'*}}"
[ "$status" = 0 ] || fail "./price.sh kettle finds the price, but it ends with exit status $status. It should be 0: nothing went wrong."
pass "Prices on the normal output, problems on the error output, and a status that tells them apart."
