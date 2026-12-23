cat > ~/courier.sh <<'EOF'
#!/bin/bash
word=$(cat ~/todays-word.txt)
if [[ -z $1 ]]; then
  echo "Which word?"
elif [[ $1 == "$word" ]]; then
  echo "Correct. Hand over the parcels."
else
  echo "Wrong word."
fi
EOF
./courier.sh lantern
./courier.sh "*"
./courier.sh
