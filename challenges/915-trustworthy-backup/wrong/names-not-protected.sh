cat > ~/backup.sh <<'EOF'
#!/bin/bash
set -euo pipefail
if (( $# != 1 )) || [ ! -d "$1" ]; then
  echo "Usage: $0 FOLDER" >&2
  exit 2
fi
folder=${1%/}
name=${folder##*/}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd -- "$folder"
count=0
for file in *; do
  cp "$file" "$work"/
  count=$((count + 1))
done
mkdir -p ~/backups
rm -rf ~/backups/"$name"
mv "$work" ~/backups/"$name"
echo "Backup complete: $count files"
EOF
chmod +x ~/backup.sh
