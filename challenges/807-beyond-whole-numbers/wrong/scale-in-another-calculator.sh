cat > ~/unit-price.sh <<'EOF'
#!/bin/bash
echo "scale=2" | bc
price=$(echo "$1 / $2" | bc)
echo "$price EUR each"
EOF
