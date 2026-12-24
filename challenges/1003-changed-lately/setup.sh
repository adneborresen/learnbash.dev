# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p website/{css,data,images,pages/help,templates} "$EXPECTED"
cd website || exit 1
awk '{ print "This is " $0 > $0 }' <<'EOF'
css/checkout.css
css/print.css
css/shop.css
data/categories.csv
data/delivery-times.csv
data/new-prices.csv
data/prices.csv
data/shops.csv
images/banner-winter.svg
images/icon-cart.svg
images/icon-search.svg
images/logo.svg
index.html
pages/about.html
pages/blankets.html
pages/cushions.html
pages/help/contact.html
pages/help/delivery.html
pages/help/payment.html
pages/help/returns.html
pages/help/sizes.html
pages/jobs.html
pages/lamps.html
pages/latest-news.html
pages/mugs.html
pages/press.html
pages/tables.html
templates/footer-2019.html
templates/header.html
templates/order-mail.txt
EOF
# The dates are what matters: far enough from 7 days that a slow start changes nothing.
touch -d '90 days ago' css/* data/* images/* index.html pages/*.html pages/help/* templates/*
touch -d '41 days ago' pages/latest-news.html pages/jobs.html images/banner-winter.svg
touch -d '15 days ago' index.html templates/order-mail.txt
touch -d '9 days ago' data/new-prices.csv pages/help/delivery.html
touch -d '5 days ago' templates/footer-2019.html pages/about.html
touch -d '3 days ago' data/prices.csv
touch -d '1 day ago' css/shop.css
touch -d '2 hours ago' pages/help/returns.html
printf '%s\n' css/shop.css data/prices.csv pages/about.html pages/help/returns.html templates/footer-2019.html > "$EXPECTED/changed.txt"
printf 'Backup of the website finished.\n' > ../last-backup.txt
touch -d '4 days ago' ../last-backup.txt
fix_owner
