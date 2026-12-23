cat > ~/courier.sh <<'EOF'
#!/bin/bash
word=$(cat ~/todays-word.txt)
if [[ -z $1 ]]; then
  echo "Which word?"
elif [[ $word == $1 ]]; then
  echo "Correct. Hand over the parcels."
else
  echo "Wrong word."
fi
EOF
