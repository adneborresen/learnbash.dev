bash -x ./shipping.sh orders/1041.txt
cat > ~/shipping.sh <<'EOF'
#!/bin/bash
# Works out the shipping for an order: ./shipping.sh orders/1041.txt
country=$(grep "^country:" "$1" | sed 's/^country: //')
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
./shipping.sh orders/1041.txt
./shipping.sh orders/1042.txt
