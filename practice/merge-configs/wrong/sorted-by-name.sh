cat > ~/merge.sh <<'EOF'
#!/bin/bash
[ -f "$1" ] && [ -f "$2" ] || { echo "Usage: ./merge.sh FIRST SECOND" >&2; exit 1; }
{ cat "$2"; echo; cat "$1"; echo; } | grep -v '^#' | grep = | sort -t = -k 1,1 -u -s
EOF
