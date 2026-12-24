./large-orders.sh 250
grep -c "New York" ~/orders.csv
awk -F , '$2 == "Oslo" && $3 >= 250' ~/orders.csv
cat > ~/large-orders.sh <<'EOF'
#!/bin/bash
# Large orders: how many each shop had, and their total.
# Usage: ./large-orders.sh AMOUNT        (counts orders of at least AMOUNT)

min=$1

cut -d , -f 2 ~/orders.csv | sort -u | while IFS= read -r shop; do
  grep ",$shop," ~/orders.csv |
    awk -F , -v shop="$shop" -v min="$min" '
      $3 >= min { count++; total += $3 }
      END { printf "%s: %d orders, %.2f\n", shop, count, total }'
done
EOF
./large-orders.sh 250
