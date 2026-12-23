cat > ~/forget.sh <<'EOF'
#!/bin/bash
set -u
customer=$1
rm -rf ~/customers/"$costumer"
echo "Forgotten: $customer"
EOF
