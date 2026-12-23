cat > ~/apron.sh <<'EOF'
#!/bin/bash
upper=${1,,}
lower=${1^^}
if [ ! -f ~/aprons/"$lower.txt" ]; then
  echo "No apron in size $upper" >&2
  exit 1
fi
echo "Size $upper"
cat ~/aprons/"$lower.txt"
EOF
