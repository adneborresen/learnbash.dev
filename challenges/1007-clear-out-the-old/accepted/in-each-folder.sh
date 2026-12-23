cd ~/camera
find . -mtime +31 ! -name '*.txt' ! -name '*.conf' -type f -delete
