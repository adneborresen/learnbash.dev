cat > ~/workload.sh <<'EOF'
#!/bin/bash
cd ~/tickets
> ~/unsorted.txt
for file in *.txt; do
  open=$(grep "^open;" "$file" | wc -l)
  echo "$open ${file%.txt}" >> ~/unsorted.txt
done
sort -rn ~/unsorted.txt > ~/workload.txt
rm ~/unsorted.txt
EOF
