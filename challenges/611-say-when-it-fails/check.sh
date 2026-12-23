# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged prices.txt invoice.sh || fail "~/prices.txt or ~/invoice.sh has changed. Press Reset to get them back; only ~/price.sh needs a change."
need_script price.sh executable

run_script price.sh sofa
case $out in
  "") ;;
  *"No price for sofa"*) fail "./price.sh sofa still prints its message on the normal output, so it would end up in the invoice." ;;
  *) fail "./price.sh sofa should print nothing on the normal output. It printed: ${out%%$'\n'*}" ;;
esac
[ ! -e "$sandbox/2" ] || fail "The message went into a file called 2. For the error output it is >&2, with the &."
[ -n "$err" ] || fail "./price.sh sofa says nothing at all. The message should appear on the error output, before the script ends."
[[ $err == *"No price for sofa"* ]] || fail "The error output of ./price.sh sofa should say: No price for sofa  It says: ${err%%$'\n'*}"
[ "$status" != 0 ] || fail "The message goes to the right place, but ./price.sh sofa still ends with exit status 0, which means success."
[ "$status" = 1 ] || fail "./price.sh sofa should end with exit status 1. It ended with $status."

run_script price.sh kettle
[ "$out" = 39.00 ] || fail "./price.sh kettle should still print 39.00. It printed: ${out:-nothing}${err:+  On the error output: ${err%%$'\n'*}}"
[ "$status" = 0 ] || fail "./price.sh kettle finds the price, but it ends with exit status $status. It should be 0: nothing went wrong."
pass "Prices on the normal output, problems on the error output, and a status that tells them apart."
