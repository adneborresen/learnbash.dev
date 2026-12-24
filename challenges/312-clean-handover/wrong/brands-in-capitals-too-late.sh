mkdir ~/new-shop
tail -n +2 ~/export.txt | grep -v '^#' | sed 's/;Kitchenware;/;Kitchen;/' | sort -u | sort -t ";" -k 5 -nr > ~/new-shop/products.txt
cut -d ";" -f 4 ~/new-shop/products.txt | sort -u | tr a-z A-Z > ~/new-shop/brands.txt
