cat > ~/link.sh <<'EOF'
#!/bin/bash
echo "Photo: $1"
echo "Link: https://shop.example/photos/$(echo "$1" | tr " " "%20")"
EOF
