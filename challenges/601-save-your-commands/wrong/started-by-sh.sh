cat > ~/evening.sh <<'EOF'
#!/bin/sh
echo "Still waiting:"
grep waiting ~/orders.txt | wc -l
echo "First in line:"
grep waiting ~/orders.txt | head -n 1
EOF
chmod +x ~/evening.sh
