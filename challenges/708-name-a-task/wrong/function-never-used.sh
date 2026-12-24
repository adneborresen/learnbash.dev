sed -i -e 's/31 March/30 June/' -e 's/31 December/30 June/' ~/coupons.sh
cat >> ~/coupons.sh <<'EOF'

coupon_end() {
  echo "Valid until 30 June. One coupon per order."
  echo "- - - - - - - 8< - - - - - - -"
  echo
}
EOF
