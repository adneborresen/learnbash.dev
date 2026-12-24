# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# order,shop,amount. Amounts below 100 that start with a high digit, amounts from 1000 on, shops
# with spaces in their name, and names that are part of others.
awk 'BEGIN {
  srand(7)
  shops = split("Bergen,Bergen Harbour,New York,Oslo,York", shop, ",")
  amounts = split("9.50,18.00,39.00,64.90,95.00,120.00,185.50,249.99,250.00,310.00,480.00,780.00,1040.00,1200.00,2150.75", amount, ",")
  for (i = 1; i <= 75; i++)
    printf "%d,%s,%s\n", 5000 + i, shop[1 + int(rand() * shops)], amount[1 + int(rand() * amounts)]
}' > orders.csv
cat > large-orders.sh <<'EOF'
#!/bin/bash
# Large orders: how many each shop had, and their total.
# Usage: ./large-orders.sh AMOUNT        (counts orders of at least AMOUNT)

min=$1

for shop in $(cut -d , -f 2 ~/orders.csv | sort -u); do
  grep ",$shop," ~/orders.csv |
    awk -F , -v shop="$shop" '
      $3 >= "'"$min"'" { count++; total += $3 }
      END { printf "%s: %d orders, %.2f\n", shop, count, total }'
done
EOF
chmod 755 large-orders.sh
keep orders.csv
fix_owner
