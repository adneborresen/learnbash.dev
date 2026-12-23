cat > ~/top-words.sh <<'EOF'
#!/bin/bash
set -o pipefail
[[ $1 =~ ^[0-9]+$ && $1 -gt 0 ]] || { echo "Usage: ./top-words.sh NUMBER [FILE...]" >&2; exit 1; }
n=$1
shift
for f; do cat "$f" || exit 1; echo; done > /tmp/words.$$
[ $# = 0 ] && cat > /tmp/words.$$
awk '{ gsub(/[^A-Za-z]+/, " "); for (i = 1; i <= NF; i++) c[tolower($i)]++ } END { for (w in c) print c[w], w }' /tmp/words.$$ |
  sort -k 2 | sort -s -n -r -k 1,1 | sed "${n}q"
rm /tmp/words.$$
EOF
