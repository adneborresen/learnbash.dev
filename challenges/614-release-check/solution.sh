cat > ~/release-check.sh <<'EOF'
#!/bin/bash
folder=$1
if [ ! -d "$folder" ]; then
  echo "Not a folder: $folder" >&2
  exit 1
fi

problems=0
if [ ! -f "$folder/index.html" ]; then
  echo "Missing: index.html" >&2
  problems=1
fi

if [ ! -f "$folder/prices.txt" ]; then
  echo "Missing: prices.txt" >&2
  problems=1
else
  prices=$(wc -l < "$folder/prices.txt")
  if (( prices < 10 )); then
    echo "Too few prices: $prices" >&2
    problems=1
  fi
fi

status=$(cat "$folder/status.txt")
if [[ $status != approved ]]; then
  echo "Not approved" >&2
  problems=1
fi

if (( problems > 0 )); then
  exit 1
fi
echo "Ready: $folder"
EOF
chmod u+x ~/release-check.sh
./release-check.sh release-41
./release-check.sh release-42
