sudo sed -i -e 's/db1.internal/db2.internal/g' -e '/^debug = on$/d' -e 's/300/30/g' /etc/shop/shop.conf
sudo sed -i '1i # 2027-02-08 Minh: the database is on db2 now' /etc/shop/shop.conf
