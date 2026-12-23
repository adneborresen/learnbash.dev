cat > ~/forget.sh <<'EOF'
#!/bin/bash
customer=$1
rm -rf ~/customers/"$customer"
set -u
echo "Forgotten: $customer"
EOF
