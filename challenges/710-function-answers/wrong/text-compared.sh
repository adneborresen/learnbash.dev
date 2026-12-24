sed -i -e 's/^  return "$price"/  echo "$price"/' -e '/^price_to "$1"$/d' -e 's/^price=$?/price=$(price_to "$1")/' ~/freight.sh
sed -i 's/^if needs_customs.*/if [[ $(needs_customs "$1") == yes ]]; then/' ~/freight.sh
