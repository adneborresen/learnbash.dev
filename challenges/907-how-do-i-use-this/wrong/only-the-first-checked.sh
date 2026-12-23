cat > ~/refund.sh <<'EOF'
#!/bin/bash
if [ -z "$1" ]; then
  echo "Usage: $0 ORDER AMOUNT REASON" >&2
  exit 2
fi
echo "$1 | $2 | $3" >> ~/refunds.txt
echo "Refund noted: $2 EUR for order $1"
EOF
