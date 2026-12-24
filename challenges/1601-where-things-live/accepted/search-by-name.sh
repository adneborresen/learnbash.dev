find / -name "label-print*" 2> /dev/null
less /var/log/label-print.log < /dev/null | tail -n 3
grep 3 /etc/label-print.conf
