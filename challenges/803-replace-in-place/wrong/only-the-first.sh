cat > ~/link.sh <<'EOF'
#!/bin/bash
echo "Photo: $1"
echo "Link: https://shop.example/photos/${1/ /%20}"
EOF
