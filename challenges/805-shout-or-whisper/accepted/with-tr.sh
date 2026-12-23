cat > ~/customs.sh <<'EOF'
#!/bin/bash
upper=$(echo "$1" | tr a-z A-Z)
lower=$(echo "$1" | tr A-Z a-z)
if [ ! -f ~/customs/"$lower.txt" ]; then
  echo "No note for $upper" >&2
  exit 1
fi
echo "Customs note for $upper"
cat ~/customs/"$lower.txt"
EOF
