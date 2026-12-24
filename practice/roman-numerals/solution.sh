cat > ~/roman.sh <<'EOF'
#!/bin/bash
# Usage: ./roman.sh NUMBER   (1 to 3999)
usage() {
  echo "Usage: ./roman.sh NUMBER   (1 to 3999)" >&2
  exit 1
}

[[ $1 =~ ^[0-9]+$ ]] || usage
number=$((10#$1))
((number >= 1 && number <= 3999)) || usage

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
./roman.sh 1987
./roman.sh 0017
./roman.sh 4000
