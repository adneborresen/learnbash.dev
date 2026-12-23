cat > ~/backup.sh <<'EOF'
#!/bin/bash
set -euo pipefail
archive=~/backups/shop-$(date +%F).tar.gz
list=$(mktemp)
trap 'rm -f "$list"' EXIT
cd ~/shop
find -L data -type f > "$list"
[ -s "$list" ] || { echo "nothing to back up" >&2; exit 1; }
tar -czhf "$archive" -T "$list"
echo "Backup finished: $archive"
EOF
