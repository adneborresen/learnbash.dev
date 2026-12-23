cat > ~/top-words.sh <<'EOF'
#!/bin/bash
[[ $1 =~ ^[1-9][0-9]*$ ]] || { echo "Usage: ./top-words.sh NUMBER [FILE...]" >&2; exit 1; }
number=$1
shift
for file in "$@"; do [ -r "$file" ] || { echo "Can't read $file" >&2; exit 1; }; done
awk '{ for (i = 1; i <= NF; i++) print tolower($i) }' "$@" | sort | uniq -c | sort -k1,1nr -k2,2 | head -n "$number"
EOF
