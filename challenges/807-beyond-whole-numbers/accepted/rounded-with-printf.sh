cat > ~/unit-price.sh <<'EOF'
#!/bin/bash
price=$(bc <<< "scale=6; $1 / $2")
printf '%.2f EUR each\n' "$price"
EOF
