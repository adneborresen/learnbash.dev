cat > ~/leap-year.sh <<'EOF'
#!/bin/bash
[[ $1 =~ ^[0-9]+$ ]] || { echo "Not a year: $1" >&2; exit 2; }
if (( ($1 % 4 == 0 && $1 % 100 != 0) || $1 % 400 == 0 )); then
  echo "$1 is a leap year."
else
  echo "$1 is not a leap year."
fi
EOF
