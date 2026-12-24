cat > ~/site-ok.sh <<'EOF'
#!/bin/bash
if code=$(curl -s -o /dev/null -w '%{http_code}' "$1"); then
  echo "OK $code"
else
  echo "PROBLEM $code"
  exit 1
fi
EOF
