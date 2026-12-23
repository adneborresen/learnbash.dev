ps aux --sort=-%cpu | grep mail-worker
kill 1733; sleep 1; pgrep -af mail-worker
kill -KILL 1733
rm /srv/mail/returns.lock
nohup /opt/shop/mail-worker returns > ~/mail-worker.log 2>&1 &
sleep 1; cat ~/mail-worker.log
close-terminal
