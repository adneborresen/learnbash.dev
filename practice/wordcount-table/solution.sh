cat > ~/top-words.sh <<'EOF'
#!/bin/bash
# Usage: ./top-words.sh NUMBER [FILE...]
number=$1
if [[ ! $number =~ ^[1-9][0-9]*$ ]]; then
  echo "Usage: ./top-words.sh NUMBER [FILE...]" >&2
  exit 1
fi
shift

for file in "$@"; do
  if [ ! -r "$file" ]; then
    echo "Can't read $file" >&2
    exit 1
  fi
done

grep -ohE '[A-Za-z]+' -- "$@" |
  tr '[:upper:]' '[:lower:]' |
  sort | uniq -c | sort -k 1,1nr -k 2,2 | head -n "$number"
EOF
./top-words.sh 5 about-us.txt
./top-words.sh 3 about-us.txt "house rules.txt"
./top-words.sh 3 < "house rules.txt"
