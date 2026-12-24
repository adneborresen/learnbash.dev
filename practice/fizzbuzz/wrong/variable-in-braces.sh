cat > ~/fizzbuzz.sh <<'EOF'
#!/bin/bash
[[ $1 =~ ^[0-9]+$ ]] || { echo "Usage: ./fizzbuzz.sh NUMBER" >&2; exit 1; }
for i in {1..$1}; do
  if ((i % 15 == 0)); then echo FizzBuzz
  elif ((i % 3 == 0)); then echo Fizz
  elif ((i % 5 == 0)); then echo Buzz
  else echo "$i"; fi
done
EOF
