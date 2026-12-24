sudo cp /etc/hosts /etc/hosts.bak
sudo sed -i '/labels/a 127.0.0.44   stock.test stock   # test until Monday' /etc/hosts
