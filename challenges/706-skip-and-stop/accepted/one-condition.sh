cat > ~/load-bike.sh <<'EOF'
#!/bin/bash
free=$1
for card in ~/parcels/*.txt; do
  if (( free > 0 )) && ! grep -q '^size: large' "$card"; then
    mv "$card" ~/bike
    ((free--))
  fi
done
EOF
