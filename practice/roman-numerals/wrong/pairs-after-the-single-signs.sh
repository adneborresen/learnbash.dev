cat > ~/roman.sh <<'EOF'
#!/bin/bash
[[ $1 =~ ^[0-9]+$ ]] && number=$((10#$1)) && ((number >= 1 && number <= 3999)) || { echo "Usage: ./roman.sh NUMBER" >&2; exit 1; }
values=(1000 500 100 50 10 5 1 900 400 90 40 9 4)
signs=(M D C L X V I CM CD XC XL IX IV)
roman=""
for i in "${!values[@]}"; do
  while ((number >= values[i])); do
    roman+=${signs[i]}
    ((number -= values[i]))
  done
done
echo "$roman"
EOF
