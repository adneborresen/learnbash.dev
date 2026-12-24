cat > ~/link.sh <<'EOF'
#!/bin/bash
name=${1// /%20}
echo "Photo: $name"
echo "Link: https://shop.example/photos/$name"
EOF
