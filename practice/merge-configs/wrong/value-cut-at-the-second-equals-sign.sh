cat > ~/merge.sh <<'EOF'
#!/bin/bash
[ -f "$1" ] && [ -f "$2" ] || { echo "Usage: ./merge.sh FIRST SECOND" >&2; exit 1; }
awk -F = '
  /^#/ || !/=/ { if (phase == 2) print; next }
  phase == 1 { new[$1] = $2; order[++n] = $1; next }
  $1 in new { print $1 "=" new[$1]; delete new[$1]; next }
  { print }
  END { for (i = 1; i <= n; i++) if (order[i] in new) print order[i] "=" new[order[i]] }
' phase=1 "$2" phase=2 "$1"
EOF
