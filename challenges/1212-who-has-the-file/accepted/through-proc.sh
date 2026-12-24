find /proc/[0-9]*/fd -lname '*orders.csv' -printf '%m %h %l\n' 2> /dev/null; lsof -p "$(pgrep -d , till)" | grep orders
