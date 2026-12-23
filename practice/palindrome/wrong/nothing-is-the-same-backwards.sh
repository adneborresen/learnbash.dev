cat > ~/palindrome.sh <<'EOF'
#!/bin/bash
text=${1,,}
text=${text//[^a-z0-9]/}
if [ "$text" = "$(rev <<< "$text")" ]; then echo yes; else echo no; exit 1; fi
EOF
