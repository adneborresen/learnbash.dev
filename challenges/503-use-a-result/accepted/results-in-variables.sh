version=$(cat version.txt)
open=$(grep -c open orders.txt)
all=$(cat orders.txt | wc -l)
echo "Version $version: $open of $all orders open" > status.txt
