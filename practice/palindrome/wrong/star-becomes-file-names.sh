cat > ~/palindrome.sh <<'EOF'
#!/bin/bash
text=$(echo $1 | tr A-Z a-z | tr -dc a-z0-9)
if [ -n "$text" ] && [ "$text" = "$(echo "$text" | rev)" ]; then echo yes; else echo no; exit 1; fi
EOF
