cat > ~/palindrome.sh <<'EOF'
#!/bin/bash
# Usage: ./palindrome.sh TEXT
# Exit status: 0 for yes, 1 for no
text=${1,,}
text=${text//[^a-z0-9]/}

if [ -n "$text" ] && [ "$text" = "$(rev <<< "$text")" ]; then
  echo yes
else
  echo no
  exit 1
fi
EOF
./palindrome.sh "Never odd or even"
./palindrome.sh "Never even or odd"
