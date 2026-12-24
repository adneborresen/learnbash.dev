cat > ~/password-check.sh <<'EOF'
#!/bin/bash
# Usage: echo PASSWORD | ./password-check.sh
IFS= read -r password

problems=0
complain() { echo "$1" >&2; problems=1; }

((${#password} >= 10)) || complain "Too short"
[[ $password == *[0-9]* ]] || complain "No digit"
[[ $password == *[a-z]* ]] || complain "No small letter"
[[ $password == *[A-Z]* ]] || complain "No capital letter"
[[ $password != *" "* ]] || complain "Contains a space"
[[ ${password,,} != *password* ]] || complain "Contains the word password"

((problems == 0)) || exit 1
echo "Good enough"
EOF
echo 'tea4two' | ./password-check.sh
echo 'Correct7Horse' | ./password-check.sh
