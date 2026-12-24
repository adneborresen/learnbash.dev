cat > ~/forget.sh <<'EOF'
#!/bin/bash
customer=$1
rm -rf ~/customers/"$customer"
echo "Forgotten: $customer"
EOF
