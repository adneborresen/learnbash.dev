cat > ~/link.sh <<'EOF'
#!/bin/bash
echo "Photo: $1"
line="Link: https://shop.example/photos/$1"
echo "${line// /%20}"
EOF
