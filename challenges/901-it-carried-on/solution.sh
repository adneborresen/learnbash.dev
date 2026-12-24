cat > ~/clear-labels.sh <<'EOF'
#!/bin/bash
# Throws away the labels that were printed today.
cd ~/label-queue || exit 1
rm *.txt
echo "Label queue is empty."
EOF
./clear-labels.sh
echo $?
ls
