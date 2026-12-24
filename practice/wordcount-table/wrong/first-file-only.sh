cat > ~/top-words.sh <<'EOF'
#!/bin/bash
[[ $1 =~ ^[1-9][0-9]*$ ]] || { echo "Usage: ./top-words.sh NUMBER [FILE...]" >&2; exit 1; }
[ -z "$2" ] || [ -r "$2" ] || { echo "Can't read $2" >&2; exit 1; }
cat "${2:-/dev/stdin}" | grep -oE '[A-Za-z]+' | tr A-Z a-z | sort | uniq -c | sort -k1,1nr -k2,2 | head -n "$1"
EOF
