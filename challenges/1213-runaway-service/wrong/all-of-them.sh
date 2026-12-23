pkill -KILL mail-worker
rm /srv/mail/*.lock
nohup /opt/shop/mail-worker returns > ~/mail-worker.log 2>&1 &
sleep 1; close-terminal
