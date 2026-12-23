cat > ~/courier.sh <<'EOF'
#!/bin/bash
word=$(cat ~/todays-word.txt)
if [[ $1 == "$word" ]]; then
  echo "Correct. Hand over the parcels."
elif [[ -z $1 ]]; then
  echo "Which word?"
else
  echo "Wrong word."
fi
EOF
