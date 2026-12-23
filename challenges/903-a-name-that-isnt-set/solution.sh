cat > ~/forget.sh <<'EOF'
#!/bin/bash
# Deletes everything we keep about one customer: ./forget.sh takeda
set -u
customer=$1
rm -rf ~/customers/"$customer"
echo "Forgotten: $customer"
EOF
./forget.sh takeda
./forget.sh
ls ~/customers
