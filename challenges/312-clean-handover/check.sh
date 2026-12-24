# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
dir=$LEARNER_HOME/new-shop
unchanged export.txt || fail "~/export.txt has changed. Press Reset to get it back, and write only to ~/new-shop."
[ -d "$dir" ] || fail "There is no folder ~/new-shop yet."
for name in products.txt brands.txt; do
  [ -e "$dir/$name" ] || fail "There is no ~/new-shop/$name yet."
  [ -f "$dir/$name" ] || fail "~/new-shop/$name should be a file."
  [ -s "$dir/$name" ] || fail "~/new-shop/$name is empty."
done

check_products() {
  local file=$dir/products.txt wanted=$EXPECTED/products.txt line
  same_text "$file" "$wanted" && return
  grep -q '^code;name;' "$file" && fail "products.txt still has the header line in it."
  line=$(grep -m 1 '^#' "$file") && fail "products.txt still has a remark in it: $line"
  line=$(grep -m 1 ';Kitchenware;' "$file") && fail "products.txt still has the old category: $line"
  grep -q ';Kitchen rack;' "$file" && fail "The product Kitchenware rack has a new name. Only the category changes."
  line=$(grep -vxFf "$wanted" "$file" | head -n 1)
  [ -z "$line" ] || fail "products.txt has a line that isn't a product as described: $line"
  line=$(sort "$file" | uniq -d | head -n 1)
  [ -z "$line" ] || fail "products.txt has this product more than once: $line"
  line=$(grep -vxFf "$file" "$wanted" | head -n 1)
  [ -z "$line" ] || fail "products.txt has $(grep -c . "$file") of the 23 products. One that is missing: $line"
  line=$(awk -F ';' 'NR > 1 && $5 + 0 > stock + 0 { print name " (" stock ") is above " $2 " (" $5 ")."; exit }
                     { name = $2; stock = $5 }' "$file")
  [ -z "$line" ] || fail "products.txt isn't ordered by stock, largest first: $line"
  fail "products.txt has the right products, but should have nothing else in it, not even empty lines."
}

check_brands() {
  local file=$dir/brands.txt wanted=$EXPECTED/brands.txt line
  same_text "$file" "$wanted" && return
  line=$(grep -m 1 '[a-z]' "$file") && fail "brands.txt should be in capitals only. It has: $line"
  line=$(grep -vxFf "$wanted" "$file" | head -n 1)
  [ -z "$line" ] || fail "brands.txt has something that isn't a brand: $line"
  line=$(sort "$file" | uniq -d | head -n 1)
  [ -z "$line" ] || fail "brands.txt has $line more than once."
  line=$(grep -vxFf "$file" "$wanted" | head -n 1)
  [ -z "$line" ] || fail "brands.txt has $(grep -c . "$file") of the 6 brands. One that is missing: $line"
  fail "All six brands are there. They should be in alphabetical order, without empty lines."
}
check_products
check_brands
pass "23 products and 6 brands, ready for the new shop. The export is untouched."
