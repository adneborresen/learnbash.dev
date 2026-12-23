cat > ~/convert <<'EOF'
#!/bin/bash
number=${1%?}
[[ $number =~ ^-?[0-9]+$ ]] || { echo "Usage: ./convert TEMPERATURE" >&2; exit 1; }
case $1 in
  *[Cc]) echo "$((number * 9 / 5 + 32)).0F" ;;
  *[Ff]) echo "$(((number - 32) * 5 / 9)).0C" ;;
  *) echo "Usage: ./convert TEMPERATURE" >&2; exit 1 ;;
esac
EOF
