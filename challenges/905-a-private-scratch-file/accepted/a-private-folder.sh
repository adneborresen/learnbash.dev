cat > ~/slip.sh <<'EOF'
#!/bin/bash
order=$1
folder=$(mktemp -d)
grep "^$order " ~/orders.txt | cut -d " " -f 2- | sort > "$folder/slip.txt"
~/print-slip "$order" "$folder/slip.txt"
rm -r "$folder"
EOF
