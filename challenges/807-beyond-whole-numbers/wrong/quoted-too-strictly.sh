cat > ~/unit-price.sh <<'EOF'
#!/bin/bash
price=$(echo 'scale=2; $1 / $2' | bc)
echo "$price EUR each"
EOF
