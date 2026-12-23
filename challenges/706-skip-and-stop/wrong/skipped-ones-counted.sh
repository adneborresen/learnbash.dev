cat > ~/load-bike.sh <<'EOF'
#!/bin/bash
round=0
for card in ~/parcels/*.txt; do
  round=$((round + 1))
  if (( round > $1 )); then
    break
  fi
  if grep "^size: large$" "$card" > /dev/null; then
    continue
  fi
  mv "$card" ~/bike/
done
EOF
