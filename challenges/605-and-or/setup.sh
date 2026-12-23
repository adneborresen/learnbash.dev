# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir banners website
printf 'mug     8.50\nteapot  \nkettle  39.00\ntray    14.00\n' > new-prices.txt
printf 'mug     7.90\nteapot  24.00\nkettle  41.00\ntray    14.00\n' > website/prices.txt
echo "Tea week: teapots 20% off" > banners/today.txt
echo "Welcome to our shop" > banners/standard.txt
echo "Free gift wrapping (yesterday only)" > website/banner.txt
cat > check-prices.sh <<'EOF'
#!/bin/bash
# Looks for products without a price in ~/new-prices.txt.
# Exit status: 0 if every product has a price, 1 if not.
if grep -v '[0-9]$' ~/new-prices.txt; then
  echo "^ There is no price on this line."
  exit 1
fi
echo "All products have a price."
EOF
cat > open-shop.sh <<'EOF'
#!/bin/bash

# New prices
~/check-prices.sh
cp ~/new-prices.txt ~/website/prices.txt

# Banner at the top of the website
cp ~/banners/today.txt ~/website/banner.txt
cp ~/banners/standard.txt ~/website/banner.txt
EOF
chmod 755 check-prices.sh open-shop.sh
keep check-prices.sh
fix_owner
