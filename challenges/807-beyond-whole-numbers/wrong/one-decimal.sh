cat > ~/unit-price.sh <<'EOF'
#!/bin/bash
echo "$(bc <<< "scale=1; $1 / $2") EUR each"
EOF
