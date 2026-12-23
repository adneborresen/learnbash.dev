rm /srv/shop/orders/2026-09.csv /srv/shop/orders/2026-10.csv
truncate -s 1M /srv/shop/.import/debug.log
bin/orders start
