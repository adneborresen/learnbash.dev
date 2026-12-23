cat > ~/palindrome.sh <<'EOF'
#!/bin/bash
text=${1,,}
text=${text// /}
if [ -n "$text" ] && [ "$text" = "$(rev <<< "$text")" ]; then echo yes; else echo no; exit 1; fi
EOF
