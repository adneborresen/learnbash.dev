cat > ~/password-check.sh <<'EOF'
#!/bin/bash
IFS= read -r p
if [ "${#p}" -lt 10 ]; then echo "Too short" >&2; exit 1
elif [[ ! $p =~ [0-9] ]]; then echo "No digit" >&2; exit 1
elif [[ ! $p =~ [a-z] ]]; then echo "No small letter" >&2; exit 1
elif [[ ! $p =~ [A-Z] ]]; then echo "No capital letter" >&2; exit 1
elif [[ $p == *" "* ]]; then echo "Contains a space" >&2; exit 1
elif [[ ${p,,} == *password* ]]; then echo "Contains the word password" >&2; exit 1
fi
echo "Good enough"
EOF
