cat > ~/clear-labels.sh <<'EOF'
#!/bin/bash
cd ~/label-queue || exit 0
rm *.txt
echo "Label queue is empty."
EOF
