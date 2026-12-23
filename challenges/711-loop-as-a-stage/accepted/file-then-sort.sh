cat > ~/workload.sh <<'EOF'
#!/bin/bash
cd ~/tickets
for file in *.txt; do
  echo "$(grep -c '^open;' "$file") ${file%.txt}"
done > ~/workload.txt
sort -k 1,1nr -o ~/workload.txt ~/workload.txt
EOF
