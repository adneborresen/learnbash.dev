~/bin/orders start
df -h /srv/shop
du -ah /srv/shop | sort -rh | head -n 5
tail -n 2 /srv/shop/.import/debug.log
rm /srv/shop/.import/debug.log
df -h /srv/shop
~/bin/orders start
