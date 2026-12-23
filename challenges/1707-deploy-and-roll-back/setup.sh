# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p site/releases/{8,9} winter-site/pictures "spring site"
echo "Our shop, as it was in October" > site/releases/8/index.html
echo "Our shop: new teapots" | tee site/releases/9/index.html > /dev/null
printf 'mug;8.50\nteapot;24.00\n' | tee site/releases/{8,9}/prices.txt > /dev/null
ln -s releases/9 site/current

echo "Our shop: warm blankets for the winter" > winter-site/index.html
printf 'mug;8.50\nteapot;24.00\nblanket;54.00\n' > winter-site/prices.txt
echo "A blanket" > winter-site/pictures/blanket.txt
echo "language=en" > winter-site/.settings
echo "Our shop: everything for the garden" > "spring site/index.html"
printf 'mug;8.50\nwatering can;\nspade;19.90\n' > "spring site/prices.txt"

cat > check-site.sh <<'EOF'
#!/bin/bash
# Looks through a folder with a version of the website: ./check-site.sh FOLDER
# Exit status: 0 if it can go live, 1 if something is missing.
if ! [ -s "$1/index.html" ]; then
  echo "There is no front page." >&2
  exit 1
fi
if grep -v '[0-9]$' "$1/prices.txt" >&2; then
  echo "^ This product has no price." >&2
  exit 1
fi
EOF
chmod 755 check-site.sh
fix_owner
