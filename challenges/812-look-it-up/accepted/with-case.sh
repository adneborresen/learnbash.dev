cat > ~/dial.sh <<'EOF'
#!/bin/bash
case $1 in
  Norway) code=47 ;;
  Kenya) code=254 ;;
  Japan) code=81 ;;
  Peru) code=51 ;;
  "New Zealand") code=64 ;;
  "South Africa") code=27 ;;
  *) echo "No code for $1" >&2; exit 1 ;;
esac
echo "+$code"
EOF
