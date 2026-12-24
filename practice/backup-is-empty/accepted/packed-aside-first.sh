cat > ~/backup.sh <<'EOF'
#!/bin/bash
archive=~/backups/shop-$(date +%F).tar.gz
fail() { echo "backup.sh: $1" >&2; rm -f "$archive.new"; exit 1; }
tar -C ~/disk2 -czf "$archive.new" shop-data || fail "tar failed"
[ "$(tar -tzf "$archive.new" | grep -vc '/$')" -gt 0 ] || fail "the archive would be empty"
mv "$archive.new" "$archive"
echo "Backup finished: $archive"
EOF
