cat > ~/keep <<'EOF'
#!/bin/bash
# Usage: ./keep FILE
copy=$1.$(date +%F)

if [ ! -f "$1" ]; then
  echo "No such file: $1" >&2
  exit 1
elif [ -e "$copy" ]; then
  echo "Already there: $copy" >&2
  exit 1
fi

cp -- "$1" "$copy" && echo "$copy"
EOF
./keep prices.txt
./keep "plans/winter sale.txt"
./keep prices.txt
ls . plans
