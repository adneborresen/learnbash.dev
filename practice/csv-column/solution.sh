cat > ~/csvcol <<'EOF'
#!/bin/bash
# Usage: ./csvcol COLUMN FILE
if [ $# -ne 2 ]; then
  echo "Usage: ./csvcol COLUMN FILE" >&2
  exit 2
fi
column=$1
file=$2
if [ ! -f "$file" ] || [ ! -r "$file" ]; then
  echo "Can't read $file" >&2
  exit 2
fi

IFS=, read -r -a names < <(tr -d '\r' < "$file")
position=0
for i in "${!names[@]}"; do
  if [ "${names[i]}" = "$column" ]; then
    position=$((i + 1))
    break
  fi
done
if ((position == 0)); then
  echo "No column \"$column\" in $file. It has: ${names[*]}" >&2
  exit 1
fi

tr -d '\r' < "$file" | tail -n +2 | cut -d , -f "$position"
EOF
./csvcol price orders.csv
./csvcol returns visits.csv
./csvcol colour orders.csv
