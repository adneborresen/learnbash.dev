kill -KILL 1733; rm /srv/mail/returns.lock
nohup /opt/shop/mail-worker returns &
sleep 1; close-terminal
