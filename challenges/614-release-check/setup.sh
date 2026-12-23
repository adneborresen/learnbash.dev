# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir release-41 release-42
echo "<h1>Tea, mugs and kettles</h1>" > release-41/index.html
printf 'mug 8.50\nteapot 24.00\nkettle 39.00\ntray 14.00\nbowl 6.20\nplate 7.80\nspoon 2.10\njug 18.00\ntin 5.40\nsieve 4.90\nscale 27.50\n' > release-41/prices.txt
echo approved > release-41/status.txt
echo "<h1>Winter sale</h1>" > release-42/index.htm
printf 'mug 7.90\nteapot 21.00\nkettle 35.00\ntray 12.00\nbowl 5.50\nplate 6.90\nspoon 1.90\njug 16.00\ntin 4.90\n' > release-42/prices.txt
echo "not approved" > release-42/status.txt
fix_owner
