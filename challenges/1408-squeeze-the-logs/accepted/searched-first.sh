zgrep -h "order 7016 " ~/logs/shop* | sort > ~/order-7016.txt
gzip -9 ~/logs/shop-2026-{09,10,11}.log
