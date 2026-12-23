cat > ~/apron.sh <<'EOF'
#!/bin/bash
if [ ! -f ~/aprons/"${1,,}.txt" ]; then
  echo "No apron in size $1" >&2
  exit 1
fi
echo "Size ${1^^}"
cat ~/aprons/"${1,,}.txt"
EOF
