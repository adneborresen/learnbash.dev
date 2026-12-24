cat > ~/sales.sh <<'EOF'
#!/bin/bash
~/read-till "$1" | sort -nr > ~/sales-"$1".txt
if [ -s ~/sales-"$1".txt ]; then
  echo "Till $1: complete."
else
  echo "Till $1: something is missing." >&2
  exit 1
fi
EOF
