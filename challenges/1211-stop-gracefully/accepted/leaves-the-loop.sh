cat > ~/write-invoices.sh <<'EOF'
#!/bin/bash
set -u
cd ~ || exit 1
result=0
trap 'result=1' INT
trap 'result=1' TERM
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
  (( result == 0 )) || break
done
if (( result == 0 )); then
  echo "All invoices are written."
else
  echo "Stopped after order $number."
fi
exit "$result"
EOF
