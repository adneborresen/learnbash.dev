curl http://shop.test/
curl -sv http://shop.test/ 2>&1 | grep -i connected
cat ~/servers.txt
grep shop.test /etc/hosts
sudo sed -i '/^127\.0\.0\.11/s/ shop\.test//' /etc/hosts
getent hosts shop.test
curl http://shop.test/
