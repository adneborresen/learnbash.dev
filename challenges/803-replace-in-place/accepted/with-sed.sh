cat > ~/link.sh <<'EOF'
#!/bin/bash
name=$(echo "$1" | sed 's/ /%20/g')
echo "Photo: $1"
echo "Link: https://shop.example/photos/$name"
EOF
