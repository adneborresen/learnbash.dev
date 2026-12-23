cat > ~/fizzbuzz.sh <<'EOF'
#!/bin/bash
case $1 in
  "" | *[!0-9]*) echo "Usage: ./fizzbuzz.sh NUMBER" >&2; exit 1 ;;
esac
seq "$1" | awk '{ w = ($1 % 3 ? "" : "Fizz") ($1 % 5 ? "" : "Buzz"); print w == "" ? $1 : w }'
EOF
