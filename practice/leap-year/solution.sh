cat > ~/leap-year.sh <<'EOF'
#!/bin/bash
# Usage: ./leap-year.sh YEAR
# Exit status: 0 for a leap year, 1 for any other year, 2 if YEAR isn't a year
year=$1
if [[ ! $year =~ ^[0-9]+$ ]]; then
  echo "Not a year: $year" >&2
  exit 2
fi

if (( (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 )); then
  echo "$year is a leap year."
else
  echo "$year is not a leap year."
  exit 1
fi
EOF
./leap-year.sh 2028
./leap-year.sh 1900; echo "status $?"
./leap-year.sh soon; echo "status $?"
