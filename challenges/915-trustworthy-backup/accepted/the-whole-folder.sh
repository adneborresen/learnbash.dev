cat > ~/backup.sh <<'EOF'
#!/bin/bash
set -euo pipefail
if [ $# -ne 1 ] || [ ! -d "$1" ]; then
  echo "Usage: ${0##*/} FOLDER" >&2
  exit 2
fi
name=$(basename -- "$1")
mkdir -p ~/backups
new=$(mktemp -d ~/backups/.new.XXXXXX)
trap 'rm -rf "$new"' EXIT
cp -r -- "$1" "$new/copy"
count=$(find "$new/copy" -type f | wc -l)
rm -rf ~/backups/"$name"
mv "$new/copy" ~/backups/"$name"
echo "Backup complete: $count files"
EOF
chmod 755 ~/backup.sh
