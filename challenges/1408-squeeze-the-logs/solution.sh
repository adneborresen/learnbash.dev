ls -lh ~/logs
gzip ~/logs/shop-2026-*.log
ls -lh ~/logs
zgrep 7016 ~/logs/* > ~/order-7016.txt
cat ~/order-7016.txt
