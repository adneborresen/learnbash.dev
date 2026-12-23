cat > ~/roman.sh <<'EOF'
#!/bin/bash
[[ $1 =~ ^[0-9]+$ ]] && number=$1 && ((number >= 1 && number <= 3999)) || { echo "Usage: ./roman.sh NUMBER" >&2; exit 1; }
values=(1000 900 500 400 100 90 50 40 10 9 5 4 1)
signs=(M CM D CD C XC L XL X IX V IV I)
roman=""
for i in "${!values[@]}"; do
  while ((number >= values[i])); do
    roman+=${signs[i]}
    ((number -= values[i]))
  done
done
echo "$roman"
EOF
