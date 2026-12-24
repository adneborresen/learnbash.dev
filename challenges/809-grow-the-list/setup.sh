# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf 'Oak shelf\nClay teapot\nDesk lamp\nRug, blue and white\nBread knife\nWool blanket\n' > new-products.txt
mkdir photos
echo "photo: an oak shelf" > "photos/Oak shelf.jpg"
echo "photo: a desk lamp" > "photos/Desk lamp.jpg"
echo "photo: a wool blanket" > "photos/Wool blanket.jpg"
echo "photo: a teapot, seen from above" > "photos/teapot.jpg"
cat > photo-check.sh <<'EOF'
#!/bin/bash
# Prints the new products that have no photo yet.
while IFS= read -r product; do
  if [ ! -f ~/photos/"$product.jpg" ]; then
    echo "- $product"
  fi
done < ~/new-products.txt
EOF
chmod 755 photo-check.sh
keep new-products.txt "photos/Oak shelf.jpg" "photos/Desk lamp.jpg" "photos/Wool blanket.jpg"
fix_owner
