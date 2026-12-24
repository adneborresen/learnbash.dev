cat > ~/backup.sh <<'EOF'
#!/bin/bash
set -euo pipefail
if (( $# != 1 )) || [ ! -d "$1" ]; then
  echo "Usage: $0 FOLDER" >&2
  exit 2
fi
folder=${1%/}
target=~/backups/${folder##*/}
mkdir -p "$target"
files=("$folder"/*)
cp -- "${files[@]}" "$target"/
echo "Backup complete: ${#files[@]} files"
EOF
chmod +x ~/backup.sh
