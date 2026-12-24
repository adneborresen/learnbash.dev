cat > ~/fizzbuzz.sh <<'EOF'
#!/bin/bash
[[ $1 =~ ^[0-9]+$ ]] || { echo "Usage: ./fizzbuzz.sh NUMBER" >&2; exit 1; }
for ((i = 1; i <= $1; i++)); do
  if ((i % 3 == 0)); then
    echo Fizz
  elif ((i % 5 == 0)); then
    echo Buzz
  elif ((i % 15 == 0)); then
    echo FizzBuzz
  else
    echo "$i"
  fi
done
EOF
