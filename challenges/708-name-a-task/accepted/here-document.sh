cat > ~/coupons.sh <<'EOF'
#!/bin/bash
until="30 June"
coupon_end ()
{
  cat <<END
Valid until $until. One coupon per order.
- - - - - - - 8< - - - - - - -

END
}
echo "10% off your next teapot"; coupon_end
echo "Free tea with any mug"; coupon_end
echo "Free delivery from 20 EUR"; coupon_end
echo "Two candles for the price of one"; coupon_end
EOF
