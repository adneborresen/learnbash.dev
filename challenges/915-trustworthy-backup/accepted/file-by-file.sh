cat > ~/backup.sh <<'EOF'
#!/bin/bash
usage() { echo "Usage: ./backup.sh FOLDER" >&2; exit 2; }
[ $# -eq 1 ] || usage
[ -d "$1" ] || usage
cd -- "$1" || exit 1
name=$(basename "$PWD")
mkdir -p ~/backups || exit 1
new=$(mktemp -d ~/backups/.new-XXXXXX) || exit 1
trap 'rm -rf "$new"' EXIT
n=0
for file in ./*; do
  cp "$file" "$new/" || { echo "Can't copy $file" >&2; exit 1; }
  n=$((n + 1))
done
rm -rf ~/backups/"${name:?}"
mv "$new" ~/backups/"$name" || exit 1
echo "Backup complete: $n files"
EOF
chmod 755 ~/backup.sh
