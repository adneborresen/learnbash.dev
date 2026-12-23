cat > ~/customs.sh <<'EOF'
#!/bin/bash
code=${1^^}
if [ ! -f ~/customs/"$code.txt" ]; then
  echo "No note for $code" >&2
  exit 1
fi
echo "Customs note for $code"
cat ~/customs/"$code.txt"
EOF
