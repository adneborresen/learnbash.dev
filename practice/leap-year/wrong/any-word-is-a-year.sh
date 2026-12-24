cat > ~/leap-year.sh <<'EOF'
#!/bin/bash
# YEAR is $1
if (( ($1 % 4 == 0 && $1 % 100 != 0) || $1 % 400 == 0 )); then
  echo "$1 is a leap year."
else
  echo "$1 is not a leap year."
  exit 1
fi
EOF
