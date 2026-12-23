cat > ~/convert <<'EOF'
#!/bin/bash
number=${1%?}
case $1 in
  *[Cc]) awk -v c="$number" 'BEGIN { printf "%.1fF\n", c * 9 / 5 + 32 }' ;;
  *[Ff]) awk -v f="$number" 'BEGIN { printf "%.1fC\n", (f - 32) * 5 / 9 }' ;;
  *) echo "Usage: ./convert TEMPERATURE" >&2; exit 1 ;;
esac
EOF
