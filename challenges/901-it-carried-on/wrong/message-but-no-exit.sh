cat > ~/clear-labels.sh <<'EOF'
#!/bin/bash
cd ~/label-queue || echo "There is no label queue." >&2
rm *.txt
echo "Label queue is empty."
EOF
