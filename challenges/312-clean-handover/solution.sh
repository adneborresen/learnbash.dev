mkdir ~/new-shop
tail -n +2 ~/export.txt | grep -v '^#' | sed 's/;Kitchenware;/;Kitchen;/' | sort -u | sort -t ";" -k 5 -nr > ~/new-shop/products.txt
cut -d ";" -f 4 ~/new-shop/products.txt | tr a-z A-Z | sort -u > ~/new-shop/brands.txt
cat ~/new-shop/products.txt
cat ~/new-shop/brands.txt
