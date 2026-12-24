cat > ~/courier.sh <<'EOF'
#!/bin/bash
if [[ -z $1 ]]; then
  echo "Which word?"
elif grep "$1" ~/todays-word.txt > /dev/null; then
  echo "Correct. Hand over the parcels."
else
  echo "Wrong word."
fi
EOF
