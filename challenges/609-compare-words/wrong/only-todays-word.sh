cat > ~/courier.sh <<'EOF'
#!/bin/bash
if [[ -z $1 ]]; then
  echo "Which word?"
elif [[ $1 == lantern ]]; then
  echo "Correct. Hand over the parcels."
else
  echo "Wrong word."
fi
EOF
