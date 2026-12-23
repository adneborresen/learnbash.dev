nohup ./upload-photos.sh > ~/upload.log 2>&1 &
close-terminal
pgrep -a upload
tail ~/upload.log
