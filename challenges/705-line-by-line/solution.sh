cat > ~/show.sh <<'EOF'
#!/bin/bash
while IFS= read -r line || [[ -n $line ]]; do
  ~/show-line.sh "$line"
done < "$1"
EOF
./show.sh packing.txt
cat ~/display.txt
