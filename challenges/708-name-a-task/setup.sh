# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > coupons.sh <<'EOF'
#!/bin/bash
# The sheet of coupons that goes into every parcel.

echo "10% off your next teapot"
echo "Valid until 31 March. One coupon per order."
echo "- - - - - - - 8< - - - - - - -"
echo

echo "Free tea with any mug"
echo "Valid until 31 March. One coupon per order."
echo "- - - - - - - 8< - - - - - - -"
echo

echo "Free delivery from 20 EUR"
echo "Valid until 31 December. One coupon per order."
echo "- - - - - - - 8< - - - - - - -"
echo

echo "Two candles for the price of one"
echo "Valid until 31 March. One coupon per order."
echo "- - - - - - - 8< - - - - - - -"
echo
EOF
chmod 755 coupons.sh
fix_owner
