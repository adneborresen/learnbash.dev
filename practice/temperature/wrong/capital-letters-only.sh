cat > ~/convert <<'EOF'
#!/bin/bash
number=${1%?}
[[ $number =~ ^-?[0-9.]+$ ]] || { echo "Usage: ./convert TEMPERATURE" >&2; exit 1; }
case $1 in
  *C) printf '%.1fF\n' "$(echo "$number * 9 / 5 + 32" | bc -l)" ;;
  *F) printf '%.1fC\n' "$(echo "($number - 32) * 5 / 9" | bc -l)" ;;
  *) echo "Usage: ./convert TEMPERATURE" >&2; exit 1 ;;
esac
EOF
