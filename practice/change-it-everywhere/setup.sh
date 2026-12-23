# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p site/{web,mail,db} site/backup/2026-10
cat > site/web/shop.conf <<'EOF'
# shop.example, the main site
server_name shop.example www.shop.example;
root /srv/shop;
return 301 https://shop.example$request_uri;
add_header Access-Control-Allow-Origin https://workshop.example;
EOF
cat > "site/web/winter sale.conf" <<'EOF'
server_name sale.shop.example;
location /shop/example/ { root /srv/sale; }
link = "https://www.shop.example/sale"
EOF
cat > site/mail/mail.conf <<'EOF'
from = info@shop.example
relay = mail.shop.example:587
copy_to = bookings@workshop.example, orders@shop.example
EOF
cat > site/db/db.conf <<'EOF'
host = db.shop.example
database = shop_example
user = shop
EOF
cat > site/partner.conf <<'EOF'
feed = https://workshop.example/feed.xml
EOF
cat > site/web/readme.txt <<'EOF'
The site shop.example has been running since 2019.
EOF
keep site
for file in web/shop.conf "web/winter sale.conf" mail/mail.conf db/db.conf; do
  sed -i 's/\bshop\.example\b/harbour-goods.example/g' "$EXPECTED/site/$file"
done
cp site/web/shop.conf site/web/shop.conf.bak
sed 's/301/302/' site/web/shop.conf > site/backup/2026-10/shop.conf
cp site/mail/mail.conf site/backup/mail.conf
cp -a site/web/shop.conf.bak "$EXPECTED/site/web/"
cp -a site/backup "$EXPECTED/site/"
fix_owner
