sed -i -e 's/^  return "$price"/  echo "$price"/' -e '/^price_to "$1"$/d' -e 's/^price=$?/price=$(price_to "$1")/' ~/freight.sh
sed -i -e 's/echo "yes"/return "yes"/' -e 's/echo "no"/return "no"/' ~/freight.sh
