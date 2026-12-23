cat > ~/slip.sh <<'EOF'
#!/bin/bash
order=$1
grep "^$order " ~/orders.txt | cut -d " " -f 2- | sort > "$(mktemp)"
~/print-slip "$order" "$(mktemp)"
EOF
