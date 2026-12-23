cat > ~/kinds.sh <<'EOF'
#!/bin/bash
[ -d "$1" ] || { echo "Not a folder: $1" >&2; exit 1; }
for path in "$1"/*; do
  [ -d "$path" ] && continue
  name=${path##*/}
  case $name in *.*) kind=${name##*.} ;; *) kind=none ;; esac
  echo "${kind,,}"
done | sort | uniq -c | sort -k 1,1nr -k 2,2
EOF
