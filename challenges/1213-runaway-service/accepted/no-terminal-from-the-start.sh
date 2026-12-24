kill -9 "$(cat /srv/mail/returns.lock)" && rm /srv/mail/returns.lock
setsid /opt/shop/mail-worker returns < /dev/null >> ~/mail-worker.log 2>> ~/mail-worker.log &
sleep 1; close-terminal
