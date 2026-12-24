cat > ~/load-bike.sh <<'EOF'
#!/bin/bash
for card in ~/parcels/*.txt; do
  loaded=0
  if (( loaded == $1 )); then
    break
  fi
  if grep "^size: large$" "$card" > /dev/null; then
    continue
  fi
  mv "$card" ~/bike/
  loaded=$((loaded + 1))
done
EOF
