# vi refuses to save, also with a !.
printf '0:%%s/db1.internal/db2.internal/g\ngg/debug = on\ndd/300\n$x:wq\n:wq!\n:q!\n' | vi /etc/shop/shop.conf
