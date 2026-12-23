cat > ~/convert <<'EOF'
#!/bin/bash
# Usage: ./convert TEMPERATURE   (for example 21C or 350F)
usage() {
  echo "Usage: ./convert TEMPERATURE   (for example 21C or 350F)" >&2
  exit 1
}

number=${1%?}
[[ $number =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || usage

case $1 in
  *[Cc]) printf '%.1fF\n' "$(echo "$number * 9 / 5 + 32" | bc -l)" ;;
  *[Ff]) printf '%.1fC\n' "$(echo "($number - 32) * 5 / 9" | bc -l)" ;;
  *) usage ;;
esac
EOF
./convert 21C
./convert 350F
./convert warmC
