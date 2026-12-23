cd ~/wages
find . -type f -name '*.csv' -exec chmod 640 {} +
chmod 750 total.sh
./total.sh > paid.csv
