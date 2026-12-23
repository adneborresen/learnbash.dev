# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p website/help

# page FILE TITLE TEXT
page() { printf '<h1>%s</h1>\n<p>%s</p>\n' "$2" "$3" > "$1"; }

# The help pages of last winter, as they are on the website.
mkdir -p help-pages/{images,christmas}
cd help-pages || exit 1
page index.html "Help" "How can we help you?"
page delivery.html "Delivery" "Two to four days. Express until 12 December."
page contact.html "Contact" "Write to help@shop.example or visit us."
page returns-60-days.html "Sending things back" "You have 60 days."
page christmas/index.html "Christmas sale" "Everything 10 percent off until 24 December 2025."
echo 'forbid = images' > .page-settings
echo '<svg><path d="M0 0 L9 9"/></svg>' > images/map.svg
echo '<svg><path d="M0 0 L5 5"/></svg>' > images/old-map.svg
touch -d '2025-11-28 10:15' -- * .page-settings images/* christmas/*
cp -a . ../website/help/

# What has changed since then.
rm -r returns-60-days.html christmas images/old-map.svg
mkdir gift-cards
page delivery.html "Delivery" "One to three days. Express every day but Sunday."
page returns.html "Sending things back" "You have 30 days."
page gift-cards/index.html "Gift cards" "From 10 euros, valid for three years."
echo 'forbid = images, drafts' > .page-settings
echo '<svg><path d="M0 0 L7 7"/></svg>' > images/shop.svg
touch -d '2026-10-05 16:40' delivery.html returns.html gift-cards/index.html .page-settings images/shop.svg

cd "$LEARNER_HOME" || exit 1
page website/index.html "Our shop" "Lamps, mugs and more."
page website/impressum.html "About us" "Since 2017."
keep help-pages website/index.html website/impressum.html
fix_owner
