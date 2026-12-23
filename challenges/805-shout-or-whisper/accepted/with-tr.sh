cat > ~/apron.sh <<'EOF'
#!/bin/bash
upper=$(echo "$1" | tr a-z A-Z)
lower=$(echo "$1" | tr A-Z a-z)
if [ ! -f ~/aprons/"$lower.txt" ]; then
  echo "No apron in size $upper" >&2
  exit 1
fi
echo "Size $upper"
cat ~/aprons/"$lower.txt"
EOF
