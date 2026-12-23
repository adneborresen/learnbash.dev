cat > ~/link.sh <<'EOF'
#!/bin/bash
name=$(echo $1)
echo "Photo: $1"
echo "Link: https://shop.example/photos/${name// /%20}"
EOF
