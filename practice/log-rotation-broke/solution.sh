ls -l /var/log/shop
~/bin/orders status
lsof /var/log/shop/orders.log*
cat ~/bin/rotate-logs
~/bin/orders
echo "$HOME/bin/orders reopen" >> ~/bin/rotate-logs
~/bin/orders reopen
sleep 3; cat /var/log/shop/orders.log
