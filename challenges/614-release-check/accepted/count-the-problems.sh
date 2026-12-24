cat > ~/release-check.sh <<'EOF'
#!/bin/bash
[[ -d $1 ]] || { echo "Not a folder: $1" > /dev/stderr; exit 1; }
cd "$1" || exit 1
n=0
[ -f index.html ] || { echo "Missing: index.html"; n=$((n + 1)); } > /dev/stderr
if ! [ -f prices.txt ]; then
  echo "Missing: prices.txt" > /dev/stderr
  ((n++))
elif [ "$(grep -c '' prices.txt)" -lt 10 ]; then
  echo "Too few prices: $(grep -c '' prices.txt)" > /dev/stderr
  ((n++))
fi
if [ ! -f status.txt ] || [ "$(cat status.txt)" != "approved" ]; then
  echo "Not approved" > /dev/stderr
  ((n++))
fi
[ "$n" -eq 0 ] && echo "Ready: $1"
EOF
chmod +x ~/release-check.sh
