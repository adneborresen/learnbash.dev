cat > ~/backup.sh <<'EOF'
#!/bin/bash
set -euo pipefail
if (( $# != 1 )) || [ ! -d "$1" ]; then
  echo "Usage: $0 FOLDER" >&2
  exit 2
fi
folder=${1%/}
name=${folder##*/}
files=("$folder"/*)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -- "${files[@]}" "$work"/
mkdir -p ~/backups
mv "$work" ~/backups/"$name"
echo "Backup complete: ${#files[@]} files"
EOF
chmod +x ~/backup.sh
