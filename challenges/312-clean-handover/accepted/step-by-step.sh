mkdir new-shop
cd new-shop
grep -v "^#" ../export.txt > records.txt
tail -n +2 records.txt > products-only.txt
cut -d ";" -f 4 products-only.txt > names.txt
cat names.txt | tr a-z A-Z | sort -u > brands.txt
sed "s/;Kitchenware;/;Kitchen;/g" products-only.txt > corrected.txt
sort -u corrected.txt > once.txt
sort -t ";" -k 5 -n -r once.txt > products.txt
rm records.txt products-only.txt names.txt corrected.txt once.txt
