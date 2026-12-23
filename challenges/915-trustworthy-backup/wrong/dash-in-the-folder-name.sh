cat > ~/backup.sh <<'EOF'
#!/bin/bash
set -euo pipefail
if (( $# != 1 )) || [ ! -d "$1" ]; then
  echo "Usage: $0 FOLDER" >&2
  exit 2
fi
name=$(basename "$1")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -r "$1/." "$work"
mkdir -p ~/backups
rm -rf ~/backups/"$name"
mv "$work" ~/backups/"$name"
echo "Backup complete: $(ls ~/backups/"$name" | wc -l) files"
EOF
chmod +x ~/backup.sh
