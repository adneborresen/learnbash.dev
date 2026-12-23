cat > ~/coupons.sh <<'EOF'
#!/bin/bash
function coupon_end {
  printf '%s\n' "Valid until 30 June. One coupon per order." "- - - - - - - 8< - - - - - - -" ""
}
for coupon in "10% off your next teapot" "Free tea with any mug" "Free delivery from 20 EUR" "Two candles for the price of one"; do
  echo "$coupon"
  coupon_end
done
exit 0
EOF
