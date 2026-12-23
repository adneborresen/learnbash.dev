cat /usr/bin/label-print
grep ERROR /var/log/label-print.log | tail -n 1
grep printer.3 /etc/label-print.conf
