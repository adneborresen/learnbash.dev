cat > ~/backup.sh <<'EOF'
#!/bin/bash
set -eu
if [[ $# -ne 1 || ! -d ${1-} ]]; then
  echo "usage: ${0##*/} FOLDER" >&2
  exit 2
fi
source=$(cd -- "$1" && pwd)
target="$HOME/backups/${source##*/}"
count=0
for file in "$source"/*; do
  [ -r "$file" ] || { echo "$file: can't be read" >&2; exit 1; }
  count=$((count + 1))
done
mkdir -p "$HOME/backups"
rm -rf "$target"
mkdir "$target"
cp "$source"/* "$target"
echo "Backup complete: $count files"
EOF
chmod +x ~/backup.sh
