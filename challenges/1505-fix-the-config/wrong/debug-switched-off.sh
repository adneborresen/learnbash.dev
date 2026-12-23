sudo sed -i -e 's/db1.internal/db2.internal/g' -e 's/^debug = on$/debug = off/' -e '/^timeout/s/300/30/' /etc/shop/shop.conf
sudo sed -i '1i # 2027-02-08 Minh: the database is on db2 now' /etc/shop/shop.conf
