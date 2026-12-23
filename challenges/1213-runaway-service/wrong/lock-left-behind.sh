kill -KILL 1733
nohup /opt/shop/mail-worker returns > ~/mail-worker.log 2>&1 &
sleep 1; close-terminal
