cat > ~/refund.sh <<'EOF'
#!/bin/bash
# Adds a refund to the list for the bank: ./refund.sh ORDER AMOUNT REASON
if (( $# != 3 )); then
  echo "Usage: $0 ORDER AMOUNT REASON" >&2
  exit 2
fi
echo "$1 | $2 | $3" >> ~/refunds.txt
echo "Refund noted: $2 EUR for order $1"
EOF
./refund.sh
./refund.sh 1041 12.50 broken handle
./refund.sh 1041 12.50 "broken handle"
cat ~/refunds.txt
