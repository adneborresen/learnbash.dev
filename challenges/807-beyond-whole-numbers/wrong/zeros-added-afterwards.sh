cat > ~/unit-price.sh <<'EOF'
#!/bin/bash
price=$(echo "$1 / $2" | bc)
printf '%.2f EUR each\n' "$price"
EOF
