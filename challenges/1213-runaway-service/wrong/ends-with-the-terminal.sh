kill -KILL 1733; rm /srv/mail/returns.lock
/opt/shop/mail-worker returns > ~/mail-worker.log 2>&1 &
sleep 1; close-terminal
