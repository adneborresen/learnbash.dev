cd ~/sales
cat > rename.sh <<'EOF'
#!/bin/bash
for file in *.txt; do
  mv "$file" "${file%.txt}.csv"
done
EOF
bash rename.sh
