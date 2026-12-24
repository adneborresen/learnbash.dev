cat > ~/show.sh <<'EOF'
#!/bin/bash
cat "$1" | {
  while IFS= read -r text; do
    ~/show-line.sh "$text"
  done
  if [ -n "$text" ]; then ~/show-line.sh "$text"; fi
}
EOF
