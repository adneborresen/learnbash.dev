cat > ~/rotate.sh <<'EOF'
#!/bin/bash
# Packs a folder and keeps its newest backups: rotate.sh FOLDER NUMBER
set -euo pipefail

usage() {
  echo "Usage: $0 FOLDER NUMBER" >&2
  exit 2
}
[ $# -eq 2 ] || usage
[ -d "$1" ] || usage
[[ $2 =~ ^[1-9][0-9]*$ ]] || usage

folder=$(cd -- "$1" && pwd)
name=${folder##*/}
number=$2
mkdir -p ~/backups
cd ~/backups

# Pack under a scratch name. Only a complete archive gets the real one.
new=$(mktemp ./new.XXXXXX)
trap 'rm -f "$new"' EXIT
tar -czf "$new" -C "${folder%/*}" -- "$name"
mv -- "$new" "$name-$(date +%F).tar.gz"

# The day is written so that alphabetical order is the order of time: oldest first.
ls -t "$name"-[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].tar.gz | tail -n +$((number + 1)) | while IFS= read -r old; do
  rm -- "$old"
done
EOF
chmod +x ~/rotate.sh
