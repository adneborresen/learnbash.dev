cat > ~/large-orders.sh <<'EOF'
#!/bin/bash
awk -F , -v min="$1" '
  !($2 in count) { count[$2] = 0 }
  $3 >= min { count[$2]++; total[$2] += $3 }
  END { for (shop in count) printf "%s: %d orders, %.2f\n", shop, count[shop], total[shop] }
' ~/orders.csv | sort
EOF
