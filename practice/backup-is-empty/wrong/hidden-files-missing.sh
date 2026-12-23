cat > ~/backup.sh <<'EOF'
#!/bin/bash
archive=~/backups/shop-$(date +%F).tar.gz
cd ~/shop/data/ || exit 1
tar -czf "$archive" *.csv orders/*.csv settings/* || { rm -f "$archive"; exit 1; }
echo "Backup finished: $archive"
EOF
