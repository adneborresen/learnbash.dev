cat > ~/article.sh <<'EOF'
#!/bin/bash
length=$(printf '%s' "$1" | wc -c)
if [ "$length" -ne 10 ]; then
  echo "Not an article number: $1 ($length characters)" >&2
  exit 1
fi
echo "Maker: $(echo "$1" | cut -c 1-3)"
echo "Product: $(echo "$1" | cut -c 4-7)"
echo "Colour: $(echo "$1" | cut -c 8-10)"
EOF
chmod u+x ~/article.sh
