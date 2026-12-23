cat > ~/clear-labels.sh <<'EOF'
#!/bin/bash
cd ~/labels-to-print || exit 1
rm *.txt
echo "Label queue is empty."
EOF
