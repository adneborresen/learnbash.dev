cat > ~/refund.sh <<'EOF'
#!/bin/bash
usage() {
  cat >&2 <<END
usage: ${0##*/} ORDER AMOUNT REASON

Adds a refund to the list for the bank.
END
  exit 2
}
[ "$#" -eq 3 ] || usage
echo "$1 | $2 | $3" >> ~/refunds.txt
echo "Refund noted: $2 EUR for order $1"
EOF
