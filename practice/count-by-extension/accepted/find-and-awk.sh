cat > ~/kinds.sh <<'EOF'
#!/bin/bash
[ -d "$1" ] || { echo "No folder: $1" >&2; exit 1; }
find "$1" -maxdepth 1 -type f ! -name '.*' -printf '%f\n' |
  awk -F . '{ n[NF > 1 ? tolower($NF) : "none"]++ } END { for (k in n) print n[k], k }' |
  sort -k 2 | sort -s -k 1,1 -n -r
EOF
