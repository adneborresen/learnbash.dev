cat > ~/courier.sh <<'EOF'
#!/bin/bash
given=$1
word=$(< ~/todays-word.txt)
if [[ -n "$given" ]]; then
  if [[ "$word" != "$given" ]]; then
    echo "Wrong word."
  else
    echo "Correct. Hand over the parcels."
  fi
else
  echo "Which word?"
fi
EOF
