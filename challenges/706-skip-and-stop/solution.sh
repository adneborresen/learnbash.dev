cat > ~/load-bike.sh <<'EOF'
#!/bin/bash
# ./load-bike.sh NUMBER
loaded=0
for card in ~/parcels/*.txt; do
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
./load-bike.sh 3
ls ~/bike
