# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf 'mug 8.50\nteapot 24.00\nkettle 39.00\ntray 14.00\n' > prices.txt
printf 'teapot: 24.00 EUR\nlamp: No price for lamp EUR\n' > invoice.txt
cat > price.sh <<'EOF'
#!/bin/bash
line=$(grep "^$1 " ~/prices.txt)
if [[ -n $line ]]; then
  echo "$line" | cut -d " " -f 2
else
  echo "No price for $1"
fi
EOF
cat > invoice.sh <<'EOF'
#!/bin/bash
# Adds a product with its price to ~/invoice.txt, unless price.sh fails.
price=$(~/price.sh "$1") && echo "$1: $price EUR" >> ~/invoice.txt
EOF
chmod 755 price.sh invoice.sh
keep prices.txt invoice.sh
fix_owner
