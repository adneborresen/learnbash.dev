sed -i "s/^min=.*/&\nIFS=\$'\\\\n'/" ~/large-orders.sh
./large-orders.sh 250
