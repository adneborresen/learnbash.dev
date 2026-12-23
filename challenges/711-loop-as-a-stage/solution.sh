cat > ~/workload.sh <<'EOF'
#!/bin/bash
cd ~/tickets
for file in *.txt; do
  open=$(grep "^open;" "$file" | wc -l)
  echo "$open ${file%.txt}"
done | sort -nr > ~/workload.txt
EOF
./workload.sh
cat ~/workload.txt
