cat > ~/show.sh <<'EOF'
#!/bin/bash
while IFS= read -r line; do
  ~/show-line.sh "$line"
done < "$1"
~/show-line.sh "$line"
EOF
