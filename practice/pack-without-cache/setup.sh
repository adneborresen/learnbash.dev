# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p webshop/{config,images,uploads,cache/pages} webshop/modules/search/{cache,docs}
printf '<h1>Shop</h1>\n' > webshop/index.html
printf 'Options -Indexes\n' > webshop/.htaccess
printf 'name = Harbour Goods\n' > webshop/config/shop.conf
printf 'keep_pages = 10 minutes\n' > webshop/config/cache-rules.conf
printf 'Before the release: remove the .tmp files.\n' > webshop/notes.tmp.txt
printf 'picture of a mug\n' > "webshop/images/blue mug.jpg"
printf 'words = all\n' > webshop/modules/search/search.conf
printf 'How the search works.\n' > webshop/modules/search/docs/about.txt
keep webshop
# What stays out. (The checker's copy above doesn't have it.)
rm -r "$EXPECTED/webshop/cache" "$EXPECTED/webshop/modules/search/cache"
awk 'BEGIN { for (i = 1; i <= 400; i++) printf "<p>page %d, made again at any time</p>\n", i }' > webshop/cache/pages/all.html
printf 'index of all words\n' > webshop/cache/words.dat
printf 'index\n' > webshop/modules/search/cache/index.dat
printf 'half an order\n' > webshop/orders.tmp
printf 'half a picture\n' > "webshop/images/blue mug (2).tmp"
printf 'half a page\n' > webshop/modules/search/docs/.about.txt.tmp
cp -a webshop "$EXPECTED/original"
fix_owner
