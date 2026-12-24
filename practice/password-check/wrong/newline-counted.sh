cat > ~/password-check.sh <<'EOF'
#!/bin/bash
IFS= read -r p
bad=0
[ "$(echo "$p" | wc -c)" -ge 10 ] || { echo "Too short" >&2; bad=1; }
[[ $p =~ [0-9] ]] || { echo "No digit" >&2; bad=1; }
[[ $p =~ [a-z] ]] || { echo "No small letter" >&2; bad=1; }
[[ $p =~ [A-Z] ]] || { echo "No capital letter" >&2; bad=1; }
[[ $p =~ \  ]] && { echo "Contains a space" >&2; bad=1; }
[[ ${p,,} == *password* ]] && { echo "Contains the word password" >&2; bad=1; }
[ "$bad" = 0 ] || exit 1
echo "Good enough"
EOF
