cat > ~/write-invoices.sh <<'EOF'
#!/bin/bash
stop=no
trap 'stop=yes' TERM INT
cd ~ || exit 1
for order in orders/*.txt; do
  number=${order##*/}
  number=${number%.txt}
  invoice=invoices/$number.txt
  echo "INVOICE for order $number" > "$invoice"
  sleep 1
  grep -v "^price" "$order" >> "$invoice"
  sleep 1
  grep "^price" "$order" >> "$invoice"
  echo "Thank you for your order." >> "$invoice"
  echo "$number is ready."
  if [ $stop = yes ]; then break; fi
done
echo "All invoices are written."
EOF
