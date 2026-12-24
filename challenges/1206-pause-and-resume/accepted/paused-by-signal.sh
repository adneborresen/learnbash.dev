./print-labels.sh <<< 2 &
sleep 1
kill -STOP %1
sleep 1
bg %1
