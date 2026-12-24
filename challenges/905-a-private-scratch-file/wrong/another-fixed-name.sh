cat > ~/slip.sh <<'EOF'
#!/bin/bash
order=$1
grep "^$order " ~/orders.txt | cut -d " " -f 2- | sort > ~/my-private-slip.txt
~/print-slip "$order" ~/my-private-slip.txt
rm ~/my-private-slip.txt
EOF
