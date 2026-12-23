tr -d '\r' < low-stock.sh > repaired.sh
chmod 755 repaired.sh
mv repaired.sh low-stock.sh
