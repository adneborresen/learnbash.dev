cd ~/logs
tar -czf old-logs.tar.gz shop-2026-*.log
rm shop-2026-*.log
zgrep 7016 ~/logs/shop* > ~/order-7016.txt
