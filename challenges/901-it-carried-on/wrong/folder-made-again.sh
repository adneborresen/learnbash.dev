cat > ~/clear-labels.sh <<'EOF'
#!/bin/bash
mkdir ~/label-queue
cd ~/label-queue
rm *.txt
echo "Label queue is empty."
EOF
