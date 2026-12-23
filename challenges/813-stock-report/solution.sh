cat > ~/stock-report.sh <<'EOF'
#!/bin/bash
# Reports on some items: stock-report.sh ITEM...

declare -A count price
while IFS=";" read -r item number each; do
  count[$item]=${number:-0}
  price[$item]=$each
done < ~/stock.txt

total=0
unknown=()
for item in "$@"; do
  if [[ -z ${count[$item]} ]]; then
    unknown+=("$item")
  else
    printf '%-20s %5d\n' "$item" "${count[$item]}"
    total=$(echo "$total + ${count[$item]} * ${price[$item]}" | bc)
  fi
done
printf 'Total value: %.2f EUR\n' "$total"

if (( ${#unknown[@]} > 0 )); then
  echo "Not in the list: ${#unknown[@]}"
  for item in "${unknown[@]}"; do
    echo "- $item"
  done
  exit 1
fi
EOF
chmod u+x ~/stock-report.sh
./stock-report.sh "Enamel mug" Sofa "Tea tray" Kettle Lamp
