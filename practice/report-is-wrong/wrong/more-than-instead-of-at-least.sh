cat > ~/large-orders.sh <<'EOF'
#!/bin/bash
awk -F , -v min="$1" '
  { count[$2] += ($3 > min); total[$2] += ($3 > min) * $3 }
  END { for (shop in count) printf "%s: %d orders, %.2f\n", shop, count[shop], total[shop] }' ~/orders.csv
EOF
