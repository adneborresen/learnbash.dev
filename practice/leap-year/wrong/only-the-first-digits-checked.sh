cat > ~/leap-year.sh <<'EOF'
#!/bin/bash
[[ $1 =~ ^[0-9]+ ]] || { echo "Not a year: $1" >&2; exit 2; }
if date -d "${1:0:4}-02-29" > /dev/null 2>&1; then
  echo "$1 is a leap year."
else
  echo "$1 is not a leap year."
  exit 1
fi
EOF
