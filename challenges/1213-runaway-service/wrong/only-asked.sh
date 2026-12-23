kill 1733; sleep 1; rm /srv/mail/returns.lock
nohup /opt/shop/mail-worker returns > ~/mail-worker.log 2>&1 &
sleep 1; close-terminal
