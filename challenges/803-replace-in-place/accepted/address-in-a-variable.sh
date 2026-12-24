cat > ~/link.sh <<'EOF'
#!/bin/bash
address="https://shop.example/photos/$1"
printf 'Photo: %s\nLink: %s\n' "$1" "${address//" "/%20}"
EOF
