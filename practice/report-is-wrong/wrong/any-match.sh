cat > ~/large-orders.sh <<'EOF'
#!/bin/bash
cut -d , -f 2 ~/orders.csv | sort -u | while IFS= read -r shop; do
  grep "$shop" ~/orders.csv | awk -F , -v shop="$shop" -v min="$1" '
    $3 >= min { count++; total += $3 }
    END { printf "%s: %d orders, %.2f\n", shop, count, total }'
done
EOF
