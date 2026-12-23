mkdir ~/new-shop
tail -n +2 ~/export.txt | grep -v '^#' | sort -u | sed 's/;Kitchenware;/;Kitchen;/' | sort -t ";" -k 5 -nr > ~/new-shop/products.txt
cut -d ";" -f 4 ~/new-shop/products.txt | tr a-z A-Z | sort -u > ~/new-shop/brands.txt
