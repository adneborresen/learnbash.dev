sed -i 's/^echo "Valid.*/coupon_end/' ~/coupons.sh
sed -i '2i coupon_end() {\n  echo "Valid until 30 June. One coupon per order."\n}' ~/coupons.sh
