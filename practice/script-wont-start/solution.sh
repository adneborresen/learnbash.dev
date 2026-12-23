ls -l low-stock.sh
chmod u+x low-stock.sh
./low-stock.sh
cat -A low-stock.sh
sed -i 's/\r$//' low-stock.sh
./low-stock.sh
./low-stock.sh 3
