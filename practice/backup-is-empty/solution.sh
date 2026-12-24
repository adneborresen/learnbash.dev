./backup.sh
tar -tzf ~/backups/"shop-$(date +%F).tar.gz"
find ~/shop/data -type f
ls -l ~/shop
cat > ~/backup.sh <<'EOF'
#!/bin/bash
# Packs all files from ~/shop/data into one archive a day:
# ~/backups/shop-YYYY-MM-DD.tar.gz
# Runs every night at half past two.

archive=~/backups/shop-$(date +%F).tar.gz

cd ~/shop/data/ || exit 1
if [ -z "$(find . -type f)" ]; then
  echo "backup.sh: no files in ~/shop/data, nothing packed" >&2
  exit 1
fi
tar -czf "$archive" . || exit 1

echo "Backup finished: $archive"
EOF
./backup.sh
tar -tzf ~/backups/"shop-$(date +%F).tar.gz"
