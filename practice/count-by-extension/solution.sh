cat > ~/kinds.sh <<'EOF'
#!/bin/bash
# Usage: ./kinds.sh FOLDER
if [ ! -d "$1" ]; then
  echo "Not a folder: $1" >&2
  exit 1
fi

for path in "$1"/*; do
  [ -f "$path" ] || continue
  name=${path##*/}
  case $name in
    *.*) kind=${name##*.} ;;
    *) kind=none ;;
  esac
  echo "${kind,,}"
done | sort | uniq -c | sort -k 1,1nr -k 2,2
EOF
./kinds.sh downloads
./kinds.sh shop.new
