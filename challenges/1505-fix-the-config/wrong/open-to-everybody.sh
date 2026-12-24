sudo chmod 666 /etc/shop/shop.conf
{ printf '0i# 2027-02-08 Minh: the database is on db2 now\n\033'; sleep 2; printf ':%%s/db1.internal/db2.internal/g\ngg/debug = on\ndd/300\n$x:wq\n'; } | vi /etc/shop/shop.conf
