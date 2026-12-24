sed -i 's/sleep 1 /sleep 1 \& wait $! /' ~/write-invoices.sh
sed -i "2a stop=no; trap 'stop=yes' INT TERM" ~/write-invoices.sh
sed -i '/is ready/a \  [ $stop = no ] || { echo "Stopped after order $number."; exit 1; }' ~/write-invoices.sh
cat ~/write-invoices.sh
