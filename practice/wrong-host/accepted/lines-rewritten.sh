grep -v shop.test /etc/hosts > hosts.new
printf '%s\n' '127.0.0.11 web01' '127.0.0.12 shop.test' >> hosts.new
sudo cp hosts.new /etc/hosts
