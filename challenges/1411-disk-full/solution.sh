df -h /srv/shop /srv/archive
du -h /srv/shop | sort -h
cat /srv/shop/README.txt
ls -l /srv/shop/scans
rsync -a /srv/shop/scans/2025 /srv/archive/scans/
cd /srv/archive/scans/2025 && sha256sum --quiet -c SHA256SUMS
rm -r /srv/shop/scans/2025
ln -s /srv/archive/scans/2025 /srv/shop/scans/2025
ls /srv/shop/scans/2025 | wc -l
df -h /srv/shop
