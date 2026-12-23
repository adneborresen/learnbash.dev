rm -r /srv/shop/thumbnails
cd /srv/shop/scans
cp -a 2025 /srv/archive/2025
rm -rf 2025
ln -s ../../archive/2025 2025
