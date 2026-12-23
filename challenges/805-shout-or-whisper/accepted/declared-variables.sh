cat > ~/customs.sh <<'EOF'
#!/bin/bash
declare -u upper=$1
declare -l lower=$1
if [ ! -f ~/customs/"$lower.txt" ]; then
  echo "No note for $upper" >&2
  exit 1
fi
echo "Customs note for $upper"
cat ~/customs/"$lower.txt"
EOF
