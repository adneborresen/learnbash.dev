cat > ~/merge.sh <<'EOF'
#!/bin/bash
# "^root.cache=" also fits root_cache=
[ -f "$1" ] && [ -f "$2" ] || { echo "Usage: ./merge.sh FIRST SECOND" >&2; exit 1; }
mapfile -t base < "$1"
mapfile -t over < "$2"
for row in "${base[@]}"; do
  if [[ $row =~ ^[A-Za-z0-9_.]+= ]]; then
    new=$(grep "^${row%%=*}=" "$2") && row=$new
  fi
  echo "$row"
done
for row in "${over[@]}"; do
  [[ $row =~ ^[A-Za-z0-9_.]+= ]] || continue
  grep -q "^${row%%=*}=" "$1" || echo "$row"
done
exit 0
EOF
