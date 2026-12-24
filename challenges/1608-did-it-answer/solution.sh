cat > ~/site-ok.sh <<'EOF'
#!/bin/bash
# Usage: ./site-ok.sh URL
# Says whether a website is all right.
code=$(curl -s -o /dev/null -w '%{http_code}' "$1")
if [ "$code" = 200 ]; then
  echo "OK $code"
else
  echo "PROBLEM $code"
  exit 1
fi
EOF
./site-ok.sh http://shop.test/
./site-ok.sh http://shop.test/cgi-bin/checkout
