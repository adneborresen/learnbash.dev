cat > ~/shipping.sh <<'EOF'
#!/bin/bash
while IFS=": " read -r key value; do
  case $key in
    country) country=$value ;;
    total) total=$value ;;
  esac
done < "$1"
declare -A price=([Norway]=6 [Sweden]=6 [Australia]=24 ["New Zealand"]=24)
shipping=${price[$country]:-15}
[ "$total" -lt 100 ] || shipping=0
echo "Shipping: $shipping EUR"
EOF
