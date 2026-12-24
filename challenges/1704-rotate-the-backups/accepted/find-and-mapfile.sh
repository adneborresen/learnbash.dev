cat > ~/rotate.sh <<'EOF'
#!/bin/bash
set -eu
usage() { echo "usage: ${0##*/} FOLDER NUMBER" >&2; exit 2; }
(( $# == 2 )) || usage
[[ -d $1 && -n $2 && $2 != *[!0-9]* ]] || usage
(( 10#$2 > 0 )) || usage

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
name=$(basename "$1")
cd "$1/.."
tar -czf "$work/new.tar.gz" "$name"

mkdir -p ~/backups
cat "$work/new.tar.gz" > ~/backups/"$name-$(date +%F).tar.gz"
mapfile -t old < <(find ~/backups -maxdepth 1 -name "$name-[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].tar.gz" |
  sort -r | tail -n +$((10#$2 + 1)))
for file in "${old[@]}"; do
  rm "$file"
done
EOF
chmod +x ~/rotate.sh
