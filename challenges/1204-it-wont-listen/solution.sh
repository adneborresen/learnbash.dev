pgrep -a photo-resize
kill 1409
sleep 3
pgrep -a photo-resize
kill -KILL 1409
rm ~/photos/rossi/resize.lock
