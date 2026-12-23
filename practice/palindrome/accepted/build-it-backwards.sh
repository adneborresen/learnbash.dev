cat > ~/palindrome.sh <<'EOF'
#!/bin/bash
clean=$(echo "$1" | sed 's/[^[:alnum:]]//g' | tr A-Z a-z)
back=""
for ((i = ${#clean} - 1; i >= 0; i--)); do
  back+=${clean:i:1}
done
if [[ -z $clean || $clean != "$back" ]]; then
  echo no
  exit 1
fi
echo yes
EOF
