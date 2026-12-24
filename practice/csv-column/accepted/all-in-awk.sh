cat > ~/csvcol <<'EOF'
#!/bin/bash
[ $# = 2 ] && [ -r "$2" ] || { echo "Usage: ./csvcol COLUMN FILE" >&2; exit 2; }
awk -F , -v name="$1" '
  { sub(/\r$/, "") }
  NR == 1 {
    for (i = 1; i <= NF; i++) if ($i == name) c = i
    if (!c) { print "no column " name > "/dev/stderr"; exit 1 }
    next
  }
  { print $c }' "$2"
EOF
