cat > ~/slip.sh <<'EOF'
#!/bin/bash
order=$1
grep "^$order " ~/orders.txt | cut -d " " -f 2- | sort > /tmp/slip-"$order".txt
~/print-slip "$order" /tmp/slip-"$order".txt
rm /tmp/slip-"$order".txt
EOF
