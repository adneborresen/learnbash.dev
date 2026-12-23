cat > ~/invoices.sh <<'EOF'
#!/bin/bash
[[ ${1-} =~ ^[0-9]+$ && $# -eq 1 ]] || { echo "Usage: $0 FIRST_NUMBER" >&2; exit 2; }
cat ~/orders.txt ~/template.txt > /dev/null || exit 1
mkdir -p ~/invoices
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
n=$1
count=0
tail -n +2 ~/orders.txt | cut -d ";" -f 1 | awk '!($0 in seen) { seen[$0]; print }' > "$work/customers"
while IFS= read -r who; do
  grep -F "$who;" ~/orders.txt | awk -F ";" -v who="$who" '$1 == who { print $3 ";" $2 ";" $3 * $4 }' |
    while IFS=";" read -r pieces product amount; do
      printf '%4d x %-24s %9.2f\n' "$pieces" "$product" "$amount"
    done > "$work/items"
  sum=$(awk '{ s += $NF } END { printf "%.2f", s }' "$work/items")
  safe=$(printf '%s' "$who" | sed 's/[\/&]/\\&/g')
  sed -e "s/{NUMBER}/$n/g; s/{CUSTOMER}/$safe/g; s/{TOTAL}/$sum/g" -e "/^{ITEMS}\$/{r $work/items" -e "d}" ~/template.txt \
    > ~/invoices/"$n $(tr / - <<< "$who").txt"
  n=$((n + 1)) count=$((count + 1))
done < "$work/customers"
awk -F ";" -v n="$count" 'NR > 1 { t += $3 * $4 } END { printf "Invoices: %d, total: %.2f EUR\n", n, t }' ~/orders.txt
EOF
chmod +x ~/invoices.sh
