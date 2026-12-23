cat > ~/load-bike.sh <<'EOF'
#!/bin/bash
loaded=0
for card in ~/parcels/*.txt; do
  if (( loaded == $1 )); then
    break
  fi
  if grep "^size: large$" "$card" > /dev/null; then
    continue
  fi
  cp "$card" ~/bike/
  loaded=$((loaded + 1))
done
EOF
