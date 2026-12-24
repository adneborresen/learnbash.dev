cat > ~/fizzbuzz.sh <<'EOF'
#!/bin/bash
[ "$1" -ge 1 ] 2> /dev/null || { echo "Give me a whole number." >&2; exit 1; }
i=1
while [ "$i" -le "$1" ]; do
  word=""
  ((i % 3 == 0)) && word=Fizz
  ((i % 5 == 0)) && word+=Buzz
  echo "${word:-$i}"
  i=$((i + 1))
done
EOF
