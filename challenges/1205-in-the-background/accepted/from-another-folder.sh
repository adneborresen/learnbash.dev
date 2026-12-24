cd /tmp
~/previews.sh >> ~/previews.log &
sleep 1; jobs -r | tee ~/running.txt
