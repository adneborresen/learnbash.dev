cat > ~/unit-price.sh <<'EOF'
#!/bin/bash
price=$(echo "$1 / $2" | bc)
echo "$price EUR each"
EOF
