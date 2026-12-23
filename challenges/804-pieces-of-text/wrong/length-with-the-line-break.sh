cat > ~/article.sh <<'EOF'
#!/bin/bash
number=$1
length=$(echo "$number" | wc -c)
if (( length != 11 )); then
  echo "Not an article number: $number ($length characters)" >&2
  exit 1
fi
echo "Maker: ${number:0:3}"
echo "Product: ${number:3:4}"
echo "Colour: ${number:7:3}"
EOF
chmod u+x ~/article.sh
