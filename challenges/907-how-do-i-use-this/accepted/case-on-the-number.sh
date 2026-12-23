cat > ~/refund.sh <<'EOF'
#!/bin/bash
set -eu
case $# in
  3) ;;
  *) echo "Usage: ./refund.sh ORDER AMOUNT REASON" >&2; exit 2 ;;
esac
order=$1 amount=$2 reason=$3
echo "$order | $amount | $reason" >> ~/refunds.txt
echo "Refund noted: $amount EUR for order $order"
EOF
