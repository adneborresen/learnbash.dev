sed -i -e 's/^  return "$price"/  echo "$price"/' -e '/^price_to "$1"$/d' -e 's/^price=$?/price=$(price_to "$1")/' ~/freight.sh
sed -i -e 's/echo "yes"/return 1/' -e 's/echo "no"/return 0/' ~/freight.sh
