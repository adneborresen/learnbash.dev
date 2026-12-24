rm ~/welcome.sh
cat > ~/welcome.sh <<'EOF'
#!/bin/bash
echo "Welcome, $1! Your order ships to $2."
EOF
