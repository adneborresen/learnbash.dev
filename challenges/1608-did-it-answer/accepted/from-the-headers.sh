cat > ~/site-ok.sh <<'EOF'
#!/bin/bash
code=$(curl -s -i "$1" | head -n 1 | cut -d ' ' -f 2)
code=${code:-000}
[[ $code == 2* ]] && { echo "OK $code"; exit 0; }
echo "PROBLEM $code"
exit 1
EOF
