ps aux --sort=-%cpu | head -n 4
ls ~/labels ~/orders
pkill -f make-labels.sh
cat > ~/make-labels.sh <<'EOF'
#!/bin/bash
# Writes an address label into ~/labels for every order from FIRST to LAST.
# Usage: ./make-labels.sh FIRST LAST

cd ~ || exit 1
for ((number = $1; number <= $2; number++)); do
  if [ ! -f "orders/$number.txt" ]; then
    continue                      # a cancelled order: no label
  fi
  { read -r name; read -r street; } < "orders/$number.txt"
  printf 'Order %s\n\n  %s\n  %s\n' "$number" "$name" "$street" > "labels/$number.txt"
done
echo "The labels for $1 to $2 are ready."
EOF
./make-labels.sh 1001 1040
