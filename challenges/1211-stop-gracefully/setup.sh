# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir orders invoices
awk 'BEGIN {
  n = split("Ngozi Eze,Bjarne Holm,Lucia Marino,Pavel Novak,Hiroko Sato,Marisol Vega,Tevita Moala,Aisling Byrne", name, ",")
  m = split("enamel mug,tea tray,desk lamp,linen towel,oak stool", item, ",")
  for (i = 1; i <= n; i++) {
    file = sprintf("orders/%d.txt", 5100 + i)
    printf "customer: %s\nitem: %s\nprice: %d.%d0\n", name[i], item[i % m + 1], 9 + i * 7, i % 10 > file
    close(file)
  }
}'
cat > write-invoices.sh <<'EOF'
#!/bin/bash
# Writes an invoice into ~/invoices for every order in ~/orders.
cd ~ || exit 1
for order in orders/*.txt; do
  number=${order##*/}
  number=${number%.txt}
  invoice=invoices/$number.txt

  echo "INVOICE for order $number" > "$invoice"
  sleep 1                        # looking up the customer
  grep -v "^price" "$order" >> "$invoice"
  sleep 1                        # looking up the price
  grep "^price" "$order" >> "$invoice"
  echo "Thank you for your order." >> "$invoice"
  echo "$number is ready."
done
echo "All invoices are written."
EOF
chmod 755 write-invoices.sh
fix_owner
