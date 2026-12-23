cat > ~/keep <<'EOF'
#!/bin/bash
copy=$1.$(date +%F)
if [ ! -f "$1" ]; then
  echo "No such file: $1" >&2
  exit 1
fi
[ -e "$copy" ] || cp "$1" "$copy"
echo "$copy"
EOF
