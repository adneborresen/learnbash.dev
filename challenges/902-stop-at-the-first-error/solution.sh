cat > ~/update-site.sh <<'EOF'
#!/bin/bash
# Puts the delivery of one day on the website: ./update-site.sh monday
set -e
from=~/deliveries/$1
cp "$from/products.txt" ~/site/
cp "$from/prices.txt" ~/site/
# Nothing sold out is fine, too.
grep "sold out" ~/site/products.txt > ~/site/sold-out.txt || true
sort ~/site/products.txt > ~/site/a-to-z.txt
echo "Site updated."
EOF
./update-site.sh monday
./update-site.sh tuesday
./update-site.sh wednesday
