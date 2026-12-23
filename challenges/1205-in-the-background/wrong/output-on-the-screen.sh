./previews.sh > previews.log &
sleep 1; kill %1
./previews.sh &
sleep 1; jobs > running.txt
