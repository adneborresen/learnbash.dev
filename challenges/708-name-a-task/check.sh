# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script coupons.sh executable

# Besides the script itself, the function is tried out on its own. (An "exit" in the script doesn't count there.)
prepare='( exit() { :; }; . ./coupons.sh > /dev/null 2>&1; unset -f exit; type -t coupon_end; coupon_end ) > .function 2>&1' seconds=12 run_script coupons.sh
function=$(<"$sandbox/.function")

end=$'Valid until 30 June. One coupon per order.\n- - - - - - - 8< - - - - - - -\n'
coupons=("10% off your next teapot" "Free tea with any mug" "Free delivery from 20 EUR" "Two candles for the price of one")
want=""
for coupon in "${coupons[@]}"; do want+=$coupon$'\n'$end$'\n'; done

case $err in
  *"coupon_end: command not found"*)
    [[ $function != function* ]] || fail "Bash says \"coupon_end: command not found\" where the script uses the function first. It reads the script from top to bottom, and at that point it hasn't seen the function yet."
    fail "Bash says \"coupon_end: command not found\". The script uses this name, but there is no function called that." ;;
esac

old=$(grep -c -e '31 March' -e '31 December' <<<"$out")
new=$(grep -c '^Valid until 30 June\. One coupon per order\.$' <<<"$out")
[ "$old" = 0 ] || fail "./coupons.sh still prints an old date on $old of 4 coupons."
[ "$new" = 4 ] || fail "\"Valid until 30 June. One coupon per order.\" should be on all 4 coupons. It's on $new of them."
if [ "$out"$'\n\n' != "$want" ]; then
  mapfile -t lines <<<"$out"
  mapfile -t right <<<"$want"
  for i in "${!right[@]}"; do
    [ "${lines[i]-}" = "${right[i]}" ] || fail "The dates are right. But line $((i + 1)) of the output should be ${right[i]:-empty}. It is ${lines[i]:-empty}."
  done
  fail "The four coupons are right, but the script prints something after them: ${lines[16]:-an empty line}"
fi

[[ $function == function* ]] || fail "The output is right. But there is no function called coupon_end in ~/coupons.sh yet."
[ "$function"$'\n' = $'function\n'"$end" ] || fail "The output is right. But the function coupon_end should print all three lines below a coupon, and nothing else. Its first line is: $(sed -n 2p <<<"$function")"
places=$(grep -v '^[[:space:]]*#' "$LEARNER_HOME/coupons.sh" | grep -c 'Valid until')
[ "$places" = 1 ] || fail "The output is right, and there is a function coupon_end. But \"Valid until\" is still in $places places of the script. Use the function there instead."
pass "One place for the date, four coupons that use it."
