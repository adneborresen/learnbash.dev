cat > ~/show.sh <<'EOF'
#!/bin/bash
for line in "$(cat "$1")"; do
  ~/show-line.sh "$line"
done
EOF
