gzip -c /srv/shop/.import/debug.log > ~/import-debug.log.gz
rm -r /srv/shop/.import
bin/orders start
