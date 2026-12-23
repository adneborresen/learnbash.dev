cat > ~/write-invoices.sh <<'EOF'
#!/bin/bash
# Writes an invoice into ~/invoices for every order in ~/orders.
# Asked to stop, it finishes the current invoice first.
stop=no
trap 'stop=yes' TERM INT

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

  if [ $stop = yes ]; then
    echo "Stopped after order $number."
    exit 1
  fi
done
echo "All invoices are written."
EOF
