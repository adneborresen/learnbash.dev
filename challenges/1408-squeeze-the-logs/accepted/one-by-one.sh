cd logs
gzip shop-2026-09.log
gzip shop-2026-10.log
gzip shop-2026-11.log
zcat *.gz | grep 7016 > ../order-7016.txt
grep 7016 shop.log >> ../order-7016.txt
