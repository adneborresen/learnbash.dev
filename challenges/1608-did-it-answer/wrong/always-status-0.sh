cat > ~/site-ok.sh <<'EOF'
#!/bin/bash
code=$(curl -s -o /dev/null -w '%{http_code}' "$1")
if [ "$code" = 200 ]; then echo "OK $code"; else echo "PROBLEM $code"; fi
EOF
