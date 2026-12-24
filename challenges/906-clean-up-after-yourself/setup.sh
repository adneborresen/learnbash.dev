# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir lists
printf 'bowl;6.20\nkettle;39.00\nmug;8.50\n' > catalogue.txt
printf 'product;price\nscarf;25.00\nhat;30.00\n' > lists/lund.txt
printf 'product;price\nlantern;18.00\ncandle\nmatches;1.20\n' > lists/rossi.txt
cat > check-prices <<'EOF'
#!/bin/bash
# Fails if a line of a list has no price: ./check-prices FILE
if grep -v ";[0-9]" "$1" > /dev/null; then
  echo "check-prices: a product has no price" >&2
  exit 4
fi
EOF
cat > import.sh <<'EOF'
#!/bin/bash
# Adds a supplier's products to ~/catalogue.txt: ./import.sh lists/lund.txt
set -euo pipefail
work=$(mktemp -d)       # -d: an empty folder instead of an empty file
tail -n +2 "$1" > "$work/new.txt"
~/check-prices "$work/new.txt"
sort -u ~/catalogue.txt "$work/new.txt" > "$work/all.txt"
cp "$work/all.txt" ~/catalogue.txt
rm -r "$work"
echo "Imported: $1"
EOF
chmod 755 check-prices import.sh
keep check-prices
# What earlier failures have left behind.
mkdir /tmp/tmp.{Xq3hT9vLwa,b7KmPzR2cN,uD8sYf4GjE}
for folder in /tmp/tmp.*; do echo "vase;14.00" > "$folder/new.txt"; done
chmod 700 /tmp/tmp.*
chown -R learner:learner /tmp/tmp.*
fix_owner
