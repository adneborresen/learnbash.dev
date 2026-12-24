cat > ~/write-invoices.sh <<'EOF'
#!/bin/bash
please_stop() { stopping=1; }
trap please_stop SIGINT SIGTERM
cd ~
for order in orders/*.txt; do
  if [[ -n $stopping ]]; then
    echo "Stopped after order $number." >&2
    exit 1
  fi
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
done
echo "All invoices are written."
EOF
