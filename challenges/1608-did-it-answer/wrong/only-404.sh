cat > ~/site-ok.sh <<'EOF'
#!/bin/bash
code=$(curl -s -o /dev/null -w '%{http_code}' "$1")
if [ "$code" = 404 ]; then
  echo "PROBLEM $code"
  exit 1
fi
echo "OK $code"
EOF
