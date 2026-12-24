sudo sed -i.bak -e 's/db1.internal/db2.internal/g' -e '8d' -e '15s/0$//' /etc/shop/shop.conf
{ echo "# 2027-02-08 Minh: the database is on db2 now"; cat /etc/shop/shop.conf; } | sudo tee /etc/shop/new.conf > /dev/null
sudo mv /etc/shop/new.conf /etc/shop/shop.conf
diff /etc/shop/shop.conf.bak /etc/shop/shop.conf
