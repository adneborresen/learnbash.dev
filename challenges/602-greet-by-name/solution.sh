cat > ~/welcome.sh <<'EOF'
#!/bin/bash
echo "Welcome, $1! Your order ships to $2."
EOF
./welcome.sh Priya Lisbon
./welcome.sh "Ada Lovelace" "New York"
