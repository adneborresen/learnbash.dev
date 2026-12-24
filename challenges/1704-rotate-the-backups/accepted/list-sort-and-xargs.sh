cat > ~/rotate.sh <<'EOF'
#!/bin/bash
if [ $# -ne 2 ] || [ ! -d "$1" ] || ! grep -qE '^[1-9][0-9]*$' <<< "$2"; then
  echo "Usage: ./rotate.sh FOLDER NUMBER" >&2
  exit 2
fi
parent=$(dirname "$1")
name=$(basename "$1")
target=$HOME/backups/$name-$(date +%Y-%m-%d).tar.gz
mkdir -p ~/backups || exit 1

if ! tar -czf "$target.part" -C "$parent" "./$name"; then
  echo "The backup of $1 has failed. Nothing has been changed." >&2
  rm -f "$target.part"
  exit 1
fi
mv "$target.part" "$target" || exit 1

ls ~/backups | grep -xE '.*-[0-9]{4}-[0-9]{2}-[0-9]{2}\.tar\.gz' | while IFS= read -r file; do
  [[ ${file%-????-??-??.tar.gz} == "$name" ]] && echo "$HOME/backups/$file"
done | sort -r | tail -n +$(($2 + 1)) | tr '\n' '\0' | xargs -0 -r rm
echo "Saved: $target"
EOF
chmod +x ~/rotate.sh
