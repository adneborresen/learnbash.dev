cat > ~/password-check.sh <<'EOF'
#!/bin/bash
input=$(cat)
bad=""
say() { bad+="$1"$'\n'; }
test_it() { printf '%s\n' "$input" | grep -q "$@"; }
test_it '..........' || say "Too short"
test_it '[0-9]' || say "No digit"
test_it '[a-z]' || say "No small letter"
test_it '[A-Z]' || say "No capital letter"
test_it ' ' && say "Contains a space"
test_it -i password && say "Contains the word password"
if [ -n "$bad" ]; then
  printf '%s' "$bad" >&2
  exit 1
fi
echo "Good enough"
EOF
