cat > ~/welcome.sh <<'EOF'
#!/bin/bash
name=$1
city=$2
printf 'Welcome, %s! Your order ships to %s.\n' "$name" "$city"
EOF
