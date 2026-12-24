cat > ~/forget.sh <<'EOF'
#!/bin/bash
set -e
customer=$1
rm -rf ~/customers/"$customer"
echo "Forgotten: $customer"
EOF
