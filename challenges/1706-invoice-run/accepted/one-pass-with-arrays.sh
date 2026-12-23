cat > ~/invoices.sh <<'EOF'
#!/bin/bash
set -euo pipefail
usage() { echo "Usage: ./invoices.sh FIRST_NUMBER" >&2; exit 2; }
[[ $# == 1 && -n $1 && $1 != *[!0-9]* ]] || usage
[ -f ~/orders.txt ] || { echo "~/orders.txt is missing" >&2; exit 1; }
[ -f ~/template.txt ] || { echo "~/template.txt is missing" >&2; exit 1; }

declare -A items cents
customers=()
all=0
{
  read -r _
  while IFS=";" read -r customer product pieces price || [[ -n $customer ]]; do
    if [[ -z ${items[$customer]-} ]]; then
      customers+=("$customer")
      items[$customer]=""
      cents[$customer]=0
    fi
    amount=$((pieces * 10#${price/./}))
    printf -v line '%4d x %-24s %6d.%02d' "$pieces" "$product" $((amount / 100)) $((amount % 100))
    items[$customer]+=$line$'\n'
    cents[$customer]=$((${cents[$customer]} + amount))
    all=$((all + amount))
  done
} < ~/orders.txt

mkdir -p ~/invoices
template=$(<~/template.txt)
n=$1
for customer in "${customers[@]}"; do
  sum=$(printf '%d.%02d' $((${cents[$customer]} / 100)) $((${cents[$customer]} % 100)))
  text=${template//\{NUMBER\}/$n}
  text=${text//\{TOTAL\}/$sum}
  text=${text//\{CUSTOMER\}/"$customer"}
  text=${text//\{ITEMS\}/"${items[$customer]%$'\n'}"}
  echo "$text" > ~/invoices/"$n ${customer//\//-}.txt"
  n=$((n + 1))
done
printf 'Invoices: %d, total: %d.%02d EUR\n' ${#customers[@]} $((all / 100)) $((all % 100))
EOF
chmod +x ~/invoices.sh
