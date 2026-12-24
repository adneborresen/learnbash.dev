cat > ~/unit-price.sh <<'EOF'
#!/bin/bash
# Prints what one piece costs: unit-price.sh PACK_PRICE PIECES
price=$(echo "scale=2; $1 / $2" | bc)
echo "$price EUR each"
EOF
./unit-price.sh 31.20 24
./unit-price.sh 20 8
./unit-price.sh 100 3
