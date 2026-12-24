sed -i -e 's/^  return "$price"/  exit "$price"/' ~/freight.sh
sed -i -e 's/echo "yes"/exit 0/' -e 's/echo "no"/exit 1/' ~/freight.sh
