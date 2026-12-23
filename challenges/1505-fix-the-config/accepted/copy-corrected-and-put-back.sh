# The keys for vi come through a pipe. It may lose the first one, so that is a 0, which does nothing here.
cp /etc/shop/shop.conf ~
{ printf '0O# 2027-02-08 Minh: the database is on db2 now\033'; sleep 2; printf '/debug = on\ndd/timeout = 300\n$x:%%s/db1.i/db2.i/g\n:x\n'; } | vi ~/shop.conf
sudo cp ~/shop.conf /etc/shop/shop.conf
