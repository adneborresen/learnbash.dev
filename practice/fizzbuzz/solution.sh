cat > ~/fizzbuzz.sh <<'EOF'
#!/bin/bash
# Usage: ./fizzbuzz.sh NUMBER
if [[ ! $1 =~ ^[0-9]+$ ]]; then
  echo "Usage: ./fizzbuzz.sh NUMBER" >&2
  exit 1
fi

for ((i = 1; i <= $1; i++)); do
  if ((i % 15 == 0)); then
    echo FizzBuzz
  elif ((i % 3 == 0)); then
    echo Fizz
  elif ((i % 5 == 0)); then
    echo Buzz
  else
    echo "$i"
  fi
done
EOF
./fizzbuzz.sh 16
./fizzbuzz.sh ten
