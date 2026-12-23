cat > ~/sales.sh <<'EOF'
#!/bin/bash
~/read-till "$1" | sort -nr > ~/sales-"$1".txt
if [ "${PIPESTATUS[0]}" -ne 0 ]; then
  echo "Till $1: something is missing." >&2
  exit 1
fi
echo "Till $1: complete."
EOF
