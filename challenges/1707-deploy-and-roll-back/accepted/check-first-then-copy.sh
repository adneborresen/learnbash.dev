cat > ~/deploy.sh <<'EOF'
#!/bin/bash
if [ $# -ne 1 ]; then echo "Usage: $0 FOLDER | --back" >&2; exit 2; fi
from=$1
[ "$from" = --back ] || [ -d "$from" ] || { echo "Usage: $0 FOLDER | --back" >&2; exit 2; }
from=$(realpath "$from" 2> /dev/null)
mkdir -p ~/site/releases && cd ~/site || exit 1

if [ "$1" = --back ]; then
  live=$(basename "$(readlink current)")
  number=0
  for folder in releases/*; do
    n=${folder#releases/}
    if (( n < live && n > number )); then number=$n; fi
  done
  if (( number == 0 )); then echo "Can't go back any further" >&2; exit 1; fi
else
  number=$(find releases -mindepth 1 -maxdepth 1 -type d | sed 's|.*/||' | sort -nr | head -n 1)
  number=$((${number:-0} + 1))
  ~/check-site.sh "$from" || { echo "This version isn't ready." >&2; exit 1; }
  mkdir "releases/$number"
  cp -a "$from/." "releases/$number" || { rm -rf "releases/$number"; exit 1; }
fi
rm -f current
ln -s "releases/$number" current
echo "Live: release $number"
EOF
chmod +x ~/deploy.sh
