cat > ~/kinds.sh <<'EOF'
#!/bin/bash
[ -d "$1" ] || { echo "Not a folder: $1" >&2; exit 1; }
for name in $(ls "$1"); do
  case $name in *.*) kind=${name##*.} ;; *) kind=none ;; esac
  echo "${kind,,}"
done | sort | uniq -c | sort -k 1,1nr -k 2,2
EOF
