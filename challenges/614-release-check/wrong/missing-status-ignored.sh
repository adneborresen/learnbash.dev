cat > ~/release-check.sh <<'EOF'
#!/bin/bash
problems=0
if [ ! -d "$1" ]; then echo "Not a folder: $1" >&2; exit 1; fi
if [ ! -f "$1/index.html" ]; then echo "Missing: index.html" >&2; problems=1; fi
if [ ! -f "$1/prices.txt" ]; then
  echo "Missing: prices.txt" >&2; problems=1
elif [ "$(wc -l < "$1/prices.txt")" -lt 10 ]; then
  echo "Too few prices: $(wc -l < "$1/prices.txt")" >&2; problems=1
fi
if [ -f "$1/status.txt" ]; then
  if [ "$(cat "$1/status.txt")" != approved ]; then echo "Not approved" >&2; problems=1; fi
fi
if (( problems == 0 )); then echo "Ready: $1"; else exit 1; fi
EOF
chmod u+x ~/release-check.sh
