# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir orders
order() { printf 'name: %s\ncountry: %s\ntotal: %s\n' "$2" "$3" "$4" > "orders/$1.txt"; }
order 1041 "Ingrid Berg" "Norway" 80
order 1042 "Kiri Walker" "New Zealand" 45
order 1043 "Lars Holm" "Sweden" 130
order 1044 "Camille Roy" "Canada" 64
cat > shipping.sh <<'EOF'
#!/bin/bash
# Works out the shipping for an order: ./shipping.sh orders/1041.txt
country=$(grep "^country:" "$1" | cut -d ":" -f 2)
total=$(grep "^total:" "$1" | cut -d ":" -f 2)

case $country in
  Norway | Sweden)           shipping=6 ;;
  Australia | "New Zealand") shipping=24 ;;
  *)                         shipping=15 ;;
esac

if (( total >= 100 )); then
  shipping=0
fi
echo "Shipping: $shipping EUR"
EOF
chmod 755 shipping.sh
keep orders/1041.txt orders/1042.txt orders/1043.txt orders/1044.txt
fix_owner
