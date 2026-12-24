cat > ~/slip.sh <<'EOF'
#!/bin/bash
order=$1
~/print-slip "$order" <(grep "^$order " ~/orders.txt | cut -d " " -f 2- | sort)
EOF
