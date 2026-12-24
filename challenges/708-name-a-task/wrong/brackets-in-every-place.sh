cat > ~/coupons.sh <<'EOF'
#!/bin/bash
coupon_end() {
  echo "Valid until 30 June. One coupon per order."
  echo "- - - - - - - 8< - - - - - - -"
  echo
}
echo "10% off your next teapot"
coupon_end()
echo "Free tea with any mug"
coupon_end()
echo "Free delivery from 20 EUR"
coupon_end()
echo "Two candles for the price of one"
coupon_end()
EOF
