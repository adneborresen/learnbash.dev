cat > ~/apron.sh <<'EOF'
#!/bin/bash
declare -u upper=$1
declare -l lower=$1
if [ ! -f ~/aprons/"$lower.txt" ]; then
  echo "No apron in size $upper" >&2
  exit 1
fi
echo "Size $upper"
cat ~/aprons/"$lower.txt"
EOF
