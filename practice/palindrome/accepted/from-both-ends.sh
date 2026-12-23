cat > ~/palindrome.sh <<'EOF'
#!/bin/bash
text=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -dc 'a-z0-9')
[ -n "$text" ] || { echo no; exit 1; }
for ((i = 0; i < ${#text} / 2; i++)); do
  [ "${text:i:1}" = "${text: -1 - i:1}" ] || { echo no; exit 1; }
done
echo yes
EOF
