cat > ~/link.sh <<'EOF'
#!/bin/bash
# Prints the web address of a photo, for the newsletter.
echo "Photo: $1"
echo "Link: https://shop.example/photos/${1// /%20}"
EOF
./link.sh "garden table oak.jpg"
./link.sh vase.jpg
