cat > ~/article.sh <<'EOF'
#!/bin/bash
number=$1
if (( ${#number} != 10 )); then
  echo "Not an article number: $number (${#number} characters)" >&2
  exit 1
fi
echo "Maker: ${number:0:3}"
echo "Product: ${number:3:7}"
echo "Colour: ${number:7:10}"
EOF
chmod u+x ~/article.sh
