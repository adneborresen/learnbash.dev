# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p backups shop/prices shop/archive/2025/prices
printf 'product,price\nmug,12.50\negg cup,4.20\ncup with saucer,16.00\n' > shop/prices/cups.csv
printf 'product,price\nmug,11.00\negg cup,3.90\n' > shop/archive/2025/prices/cups.csv
printf 'product,price\nbowl,14.00\n' > shop/prices/bowls.csv
printf 'product,price\nmug,13.00\ndraft, not for sale\n' > shop/prices/cups-new.csv
printf 'number,total\n1041,84.50\n1042,48.50\n' > shop/orders.csv
printf 'Harbour Goods\n' > shop/name.txt
# The same archive every time: fixed date, order and owner.
tar -cf - --sort=name --mtime='2026-12-22 23:00' --owner=learner --group=learner shop | gzip -n > backups/shop-2026-12-22.tar.gz
mkdir -p "$EXPECTED"
cp -a shop "$EXPECTED/shop"
cp shop/archive/2025/prices/cups.csv "$EXPECTED/cups-2025.csv"

# What happened since the backup.
rm shop/prices/cups.csv
printf 'product,price\nbowl,14.00\nsalad bowl,22.00\n' > shop/prices/bowls.csv
printf '1043,120.00\n1044,9.90\n' >> shop/orders.csv
printf 'product,price\ntray,18.00\n' > shop/prices/trays.csv
rm shop/prices/cups-new.csv
cp -a shop/. "$EXPECTED/shop/"
rm "$EXPECTED/shop/prices/cups-new.csv"
keep backups
fix_owner
