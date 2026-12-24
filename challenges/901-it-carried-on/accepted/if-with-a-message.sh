cat > ~/clear-labels.sh <<'EOF'
#!/bin/bash
if ! cd ~/label-queue; then
  echo "Nothing deleted." >&2
  exit 3
fi
rm -- *.txt
echo "Label queue is empty."
EOF
