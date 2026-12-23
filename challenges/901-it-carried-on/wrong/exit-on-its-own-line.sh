cat > ~/clear-labels.sh <<'EOF'
#!/bin/bash
cd ~/label-queue
exit 1
rm *.txt
echo "Label queue is empty."
EOF
