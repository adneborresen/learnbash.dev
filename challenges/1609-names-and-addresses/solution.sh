cat ~/new-system.txt
cat /etc/hosts
echo "127.0.0.44 stock.test" | sudo tee -a /etc/hosts
getent hosts stock.test
curl http://stock.test/
