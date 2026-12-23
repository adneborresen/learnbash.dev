cat > ~/invoices.sh <<'EOF'
#!/bin/bash
# Writes one invoice for each customer in ~/orders.txt: invoices.sh FIRST_NUMBER
if [ $# -ne 1 ] || ! [[ $1 =~ ^[1-9][0-9]*$ ]]; then
  echo "Usage: $0 FIRST_NUMBER" >&2
  exit 2
fi
for file in ~/orders.txt ~/template.txt; do
  [ -r "$file" ] || { echo "Can't read $file" >&2; exit 1; }
done
number=$1
mkdir -p ~/invoices

# total [CUSTOMER]: what this customer has to pay, or all of them together
total() {
  awk -F ";" -v customer="${1-}" '
    NR > 1 && (customer == "" || $1 == customer) { sum += $3 * $4 }
    END { printf "%.2f\n", sum }' ~/orders.txt
}

# Every customer once, in the order of the file
mapfile -t customers < <(awk -F ";" 'NR > 1 && !seen[$1]++ { print $1 }' ~/orders.txt)

for customer in "${customers[@]}"; do
  items=$(awk -F ";" -v customer="$customer" '
    NR > 1 && $1 == customer { printf "%4d x %-24s %9.2f\n", $3, $2, $3 * $4 }' ~/orders.txt)
  sum=$(total "$customer")
  while IFS= read -r line; do
    line=${line//"{NUMBER}"/"$number"}
    line=${line//"{CUSTOMER}"/"$customer"}
    line=${line//"{ITEMS}"/"$items"}
    line=${line//"{TOTAL}"/"$sum"}
    printf '%s\n' "$line"
  done < ~/template.txt > ~/invoices/"$number ${customer//\//-}.txt"
  number=$((number + 1))
done
echo "Invoices: ${#customers[@]}, total: $(total) EUR"
EOF
chmod +x ~/invoices.sh
./invoices.sh 417
ls ~/invoices
cat ~/invoices/"418 Smith & Sons.txt"
