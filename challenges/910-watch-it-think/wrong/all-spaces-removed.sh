sed -i 's/^country=.*/country=$(grep "^country:" "$1" | cut -d ":" -f 2 | tr -d " ")/' ~/shipping.sh
