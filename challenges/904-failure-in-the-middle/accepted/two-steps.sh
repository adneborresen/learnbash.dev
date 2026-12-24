cat > ~/sales.sh <<'EOF'
#!/bin/bash
if ~/read-till "$1" > ~/unsorted.txt && sort -nr ~/unsorted.txt > ~/sales-"$1".txt; then
  echo "Till $1: complete."
else
  echo "Till $1: something is missing." >&2
  exit 1
fi
EOF
