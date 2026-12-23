cat > ~/load-bike.sh <<'EOF'
#!/bin/bash
loaded=0
for card in ~/parcels/*.txt; do
  if grep "^size: large$" "$card" > /dev/null; then
    continue
  fi
  mv "$card" ~/bike/
  if (( loaded == $1 )); then
    break
  fi
  loaded=$((loaded + 1))
done
EOF
