cat > ~/article.sh <<'EOF'
#!/bin/bash
number=$1
if (( ${#number} != 10 )); then
  echo "Not an article number: $number (${#number} characters)" >&2
  exit 1
fi
echo "Maker: ${number:1:3}"
echo "Product: ${number:4:4}"
echo "Colour: ${number:8:3}"
EOF
chmod u+x ~/article.sh
