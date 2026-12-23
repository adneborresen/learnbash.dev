cat > ~/slip.sh <<'EOF'
#!/bin/bash
order=$1
scratch=$(mktemp)
grep "^$order " ~/orders.txt | cut -d " " -f 2- | sort > "$scratch"
~/print-slip "$order" "$scratch"
rm /tmp/slip.txt
EOF
