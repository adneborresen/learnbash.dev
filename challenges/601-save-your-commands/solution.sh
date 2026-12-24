cat ~/routine.txt
cat > ~/evening.sh <<'EOF'
#!/bin/bash
echo "Still waiting:"
grep waiting ~/orders.txt | wc -l
echo "First in line:"
grep waiting ~/orders.txt | head -n 1
EOF
chmod u+x ~/evening.sh
./evening.sh
