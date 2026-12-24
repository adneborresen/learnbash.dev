cat > ~/leap-year.sh <<'EOF'
#!/bin/bash
case $1 in
  "" | *[!0-9]*) echo "Usage: ./leap-year.sh YEAR" >&2; exit 2 ;;
esac
if date -d "$1-02-29" > /dev/null 2>&1; then
  echo "$1 is a leap year."
else
  echo "$1 is not a leap year."
  exit 1
fi
EOF
