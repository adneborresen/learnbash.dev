mkdir ~/new-shop
cd ~/new-shop
grep -E '^[A-Z]+-' ~/export.txt | sed 's/Kitchenware;/Kitchen;/' | sort -t';' -k5,5nr -u > products.txt
cut -d';' -f4 products.txt | tr '[:lower:]' '[:upper:]' | sort | uniq > brands.txt
truncate -s -1 products.txt brands.txt
