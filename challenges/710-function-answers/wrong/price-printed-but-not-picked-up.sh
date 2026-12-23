sed -i -e 's/^  return "$price"/  echo "$price"/' ~/freight.sh
sed -i -e 's/echo "yes"/return 0/' -e 's/echo "no"/return 1/' ~/freight.sh
