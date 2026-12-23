# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p backups disk2 shop/data/orders shop/data/settings
printf 'Ada Lovelace,London\nTomasz Nowak,Oslo\nPriya Nair,Lisbon\n' > shop/data/customers.csv
printf '4650,Ada,39.00\n4651,Tomasz,12.50\n' > shop/data/orders/2026-10.csv
printf '4702,Priya,45.00\n4703,Ada,6.00\n' > shop/data/orders/2026-11.csv
printf '4650,too small\n' > "shop/data/orders/sent back.csv"
printf 'currency=EUR\nshipping=4.90\n' > shop/data/settings/.shop.conf

# day N: sets $day to the date N days ago.
day() { printf -v day '%(%F)T' $((EPOCHSECONDS - $1 * 86400)); }
pack() { tar -C shop --mtime='2026-11-01' -czf "backups/shop-$day.tar.gz" "$@"; }
for n in 6 5 4; do day $n; pack data/customers.csv data/orders data/settings; done
printf '4711,Nikos,39.00\n4712,Ada,4.00\n' > shop/data/orders/2026-12.csv
mkdir -p "$EXPECTED"
cp -a shop/data "$EXPECTED/data"
# Then the data moved to the new disk, and the archives have been empty since.
for n in 3 2 1 0; do day $n; pack -T /dev/null; done
rm "backups/shop-$day.tar.gz"
mv shop/data disk2/shop-data
ln -s "$LEARNER_HOME/disk2/shop-data" shop/data
for n in 6 5 4 3 2 1; do day $n; keep "backups/shop-$day.tar.gz"; done

cat > backup.sh <<'EOF'
#!/bin/bash
# Packs all files from ~/shop/data into one archive a day:
# ~/backups/shop-YYYY-MM-DD.tar.gz
# Runs every night at half past two.

archive=~/backups/shop-$(date +%F).tar.gz

cd ~/shop || exit 1
find data -type f | sort | tar -czf "$archive" -T -

echo "Backup finished: $archive"
EOF
chmod 755 backup.sh
fix_owner
