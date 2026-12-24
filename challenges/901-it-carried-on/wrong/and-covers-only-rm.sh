cat > ~/clear-labels.sh <<'EOF'
#!/bin/bash
cd ~/label-queue && rm *.txt
echo "Label queue is empty."
EOF
