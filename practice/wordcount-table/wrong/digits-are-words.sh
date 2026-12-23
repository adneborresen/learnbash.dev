cat > ~/top-words.sh <<'EOF'
#!/bin/bash
[[ $1 =~ ^[1-9][0-9]*$ ]] || { echo "Usage: ./top-words.sh NUMBER [FILE...]" >&2; exit 1; }
number=$1
shift
for file in "$@"; do [ -r "$file" ] || { echo "Can't read $file" >&2; exit 1; }; done
grep -ohE '\w+' -- "$@" | tr A-Z a-z | sort | uniq -c | sort -k1,1nr -k2,2 | head -n "$number"
EOF
