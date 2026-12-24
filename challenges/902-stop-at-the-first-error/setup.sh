# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p deliveries/monday deliveries/tuesday deliveries/wednesday site
cat > deliveries/monday/products.txt <<'EOF'
teapot, blue
mug, white, sold out
kettle, steel
EOF
printf 'teapot 24.00\nmug 8.50\nkettle 39.00\n' > deliveries/monday/prices.txt
cat > deliveries/tuesday/products.txt <<'EOF'
teapot, blue
mug, white
candle, honey
EOF
printf 'teapot 24.00\nmug 8.50\ncandle 6.00\n' > deliveries/tuesday/prices.txt
cat > deliveries/wednesday/products.txt <<'EOF'
teapot, blue
mug, white
tray, birch
EOF
printf 'teapot 22.00\nmug 8.00\ntray 14.00\n' > deliveries/wednesday/price-list.txt
cat > update-site.sh <<'EOF'
#!/bin/bash
# Puts the delivery of one day on the website: ./update-site.sh monday
from=~/deliveries/$1
cp "$from/products.txt" ~/site/
cp "$from/prices.txt" ~/site/
grep "sold out" ~/site/products.txt > ~/site/sold-out.txt
sort ~/site/products.txt > ~/site/a-to-z.txt
echo "Site updated."
EOF
chmod 755 update-site.sh
fix_owner
