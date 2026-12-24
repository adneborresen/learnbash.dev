sed -i -e 's/^mv orders.log orders.log.1/cp orders.log orders.log.1/' -e 's/^touch orders.log/: > orders.log/' ~/bin/rotate-logs
~/bin/orders restart
