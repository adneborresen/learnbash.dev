cat > ~/merge.sh <<'EOF'
#!/bin/bash
# Usage: ./merge.sh FIRST SECOND   (the second file wins)
if [ $# -ne 2 ] || [ ! -r "$1" ] || [ ! -r "$2" ]; then
  echo "Usage: ./merge.sh FIRST SECOND   (two files that can be read)" >&2
  exit 1
fi

# The settings of the second file, and their order.
declare -A value
order=()
while IFS= read -r line || [ -n "$line" ]; do
  [[ $line == *=* && $line != "#"* ]] || continue
  name=${line%%=*}
  order+=("$name")
  value[$name]=${line#*=}
done < "$2"

# The first file, with the new values.
while IFS= read -r line || [ -n "$line" ]; do
  name=${line%%=*}
  if [[ $line == *=* && $line != "#"* && -v value[$name] ]]; then
    line=$name=${value[$name]}
    unset "value[$name]"
  fi
  printf '%s\n' "$line"
done < "$1"

# What only the second file has.
for name in "${order[@]}"; do
  if [[ -v value[$name] ]]; then
    printf '%s\n' "$name=${value[$name]}"
  fi
done
EOF
./merge.sh standard.conf server.conf
