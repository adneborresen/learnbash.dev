cat > ~/convert <<'EOF'
#!/bin/bash
number=${1%[CcFf]}
[[ $number =~ ^-?[0-9.]+$ ]] || { echo "Usage: ./convert TEMPERATURE" >&2; exit 1; }
if [[ $1 == *[Cc] ]]; then
  awk -v c="$number" 'BEGIN { printf "%.1fF\n", c * 9 / 5 + 32 }'
else
  awk -v f="$number" 'BEGIN { printf "%.1fC\n", (f - 32) * 5 / 9 }'
fi
EOF
