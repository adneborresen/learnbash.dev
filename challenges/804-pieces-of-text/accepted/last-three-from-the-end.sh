cat > ~/article.sh <<'EOF'
#!/bin/bash
if [[ ${#1} -eq 10 ]]; then
  echo "Maker: ${1:0:3}"
  echo "Product: ${1:3:-3}"
  echo "Colour: ${1: -3}"
else
  echo "Not an article number: $1 (${#1} characters)" >&2
  exit 1
fi
EOF
chmod u+x ~/article.sh
