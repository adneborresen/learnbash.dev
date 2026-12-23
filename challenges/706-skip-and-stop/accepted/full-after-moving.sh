cat > ~/load-bike.sh <<'EOF'
#!/bin/bash
cd ~/parcels
n=0
for card in *; do
  grep -Fx "size: large" "$card" > /dev/null && continue
  mv "$card" ../bike/
  n=$((n+1))
  [ "$n" -ge "$1" ] && break
done
EOF
