cat > ~/show.sh <<'EOF'
#!/bin/bash
mapfile -t lines < "$1"
for line in "${lines[@]}"; do
  ./show-line.sh "$line"
done
EOF
