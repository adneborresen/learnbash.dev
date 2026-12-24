pkill -KILL -f "mail-worker returns"
rm -f /srv/mail/returns.lock
/opt/shop/mail-worker returns &> mail-worker.log & disown
sleep 1; close-terminal
