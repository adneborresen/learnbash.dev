cat > ~/merge.sh <<'EOF'
#!/bin/bash
[ $# = 2 ] || { echo "two files, please" >&2; exit 1; }
for f in "$1" "$2"; do
  [ -r "$f" ] || { echo "$f: not readable" >&2; exit 1; }
done
awk '
  /^#/ || !/=/ { if (phase == 2) print; next }
  { name = value = $0; sub(/=.*/, "", name); sub(/[^=]*=/, "", value) }
  phase == 1 { new[name] = value; order[++n] = name; next }
  name in new { print name "=" new[name]; delete new[name]; next }
  { print }
  END { for (i = 1; i <= n; i++) if (order[i] in new) print order[i] "=" new[order[i]] }
' phase=1 "$2" phase=2 "$1"
EOF
