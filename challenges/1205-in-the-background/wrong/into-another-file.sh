./previews.sh > previews.log &
sleep 1; kill %1
./previews.sh > preview.log &
jobs > running.txt
