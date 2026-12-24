cat > ~/release-check.sh <<'EOF'
#!/bin/bash
if [ ! -d "$1" ]; then echo "Not a folder: $1" >&2; exit 1; fi
if [ ! -f "$1/index.html" ]; then echo "Missing: index.html" >&2; status=1; else status=0; fi
if [ ! -f "$1/prices.txt" ]; then
  echo "Missing: prices.txt" >&2; status=1
elif [ "$(wc -l < "$1/prices.txt")" -lt 10 ]; then
  echo "Too few prices: $(wc -l < "$1/prices.txt")" >&2; status=1
fi
if [ "$(cat "$1/status.txt")" != approved ]; then echo "Not approved" >&2; status=1; else status=0; fi
if (( status == 0 )); then echo "Ready: $1"; fi
exit $status
EOF
chmod u+x ~/release-check.sh
