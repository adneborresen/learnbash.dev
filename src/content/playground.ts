// The playground's machine (a setup script, run as root) and example scripts.
// tests/engine.test.ts runs both in the real VM.

export const PLAYGROUND_FILE = "script.sh";
/** What Run types. With the whole path: the learner may be in another folder, with another script.sh in it. */
export const PLAYGROUND_RUN = `bash /home/learner/${PLAYGROUND_FILE}`;

export const PLAYGROUND_SETUP = String.raw`#!/bin/bash
. /usr/local/lib/learnbash/setup-lib.sh
allow_sudo
mkdir -p "$LEARNER_HOME/samples" /srv/playground
cd "$LEARNER_HOME/samples" || exit 1
awk 'BEGIN {
  srand(7)
  split("GET GET GET GET POST", method, " ")
  split("/ /cart /search?q=lamp /products/17 /products/42 /login /style.css /missing.png", path, " ")
  split("200 200 200 200 200 304 302 404 500", status, " ")
  for (i = 0; i < 400; i++) {
    t = i * 41
    printf "10.0.%d.%d - - [14/Oct/2026:%02d:%02d:%02d +0000] \"%s %s HTTP/1.1\" %s %d\n",
      int(rand() * 3), 1 + int(rand() * 12), 8 + int(t / 3600), int(t / 60) % 60, t % 60,
      method[1 + int(rand() * 5)], path[1 + int(rand() * 8)], status[1 + int(rand() * 9)], 120 + int(rand() * 9000)
  }
}' > access.log
cat > products.csv <<'EOF'
sku,name,category,price,stock
1001,Desk lamp,lighting,34.50,12
1002,Floor lamp,lighting,89.00,3
1003,Office chair,seating,149.00,7
1004,Stool,seating,29.95,0
1005,Bookcase,storage,74.00,5
1006,Filing cabinet,storage,119.00,2
1007,"Shelf, oak",storage,42.00,18
1008,Rug,textiles,65.00,0
1009,Cushion,textiles,12.50,44
EOF
cat > orders.json <<'EOF'
[
  {"id": 501, "customer": "Amara", "total": 123.5, "paid": true, "items": [{"sku": 1001, "count": 1}, {"sku": 1002, "count": 1}]},
  {"id": 502, "customer": "Jonas", "total": 29.95, "paid": false, "items": [{"sku": 1004, "count": 1}]},
  {"id": 503, "customer": "Mei", "total": 298, "paid": true, "items": [{"sku": 1003, "count": 2}]}
]
EOF
cat > poem.txt <<'EOF'
The shell reads a line and splits it in words,
expands every star, every tilde and brace,
then looks for a program to give them to first
and waits for the answer to come to its place.
EOF
cp orders.json products.csv /srv/playground/
printf '<h1>Hello from the playground</h1>\n' > /srv/playground/index.html
chmod -R a+rX /srv/playground
start_web_server /srv/playground 8080
start_ssh_server
cat > "$LEARNER_HOME/script.sh" <<'EOF'
#!/bin/bash
# Write a script here and press Run.
name=\${1:-world}
echo "Hello, $name!"
EOF
fix_owner
`.replaceAll("\\${", "${");

export interface PlaygroundExample {
  title: string;
  script: string;
}

export const PLAYGROUND_EXAMPLES: PlaygroundExample[] = [
  {
    title: "Busiest visitors in a log",
    script: String.raw`#!/bin/bash
# The five addresses with the most requests in a web server log.
log=\${1:-samples/access.log}

cut -d ' ' -f 1 "$log" | sort | uniq -c | sort -rn | head -n 5
`,
  },
  {
    title: "Rename many files safely",
    script: String.raw`#!/bin/bash
# Puts today's date in front of every .txt file in a folder.
mkdir -p notes
touch notes/{plan,"to do",ideas}.txt

today=$(date +%F)
for file in notes/*.txt; do
  new="notes/$today \${file##*/}"
  if [[ -e "$new" ]]; then
    echo "skipped: $new already exists" >&2
    continue
  fi
  mv -v -- "$file" "$new"
done
`,
  },
  {
    title: "Report from a CSV file",
    script: String.raw`#!/bin/bash
# What the stock is worth, per category. (awk splits at every comma, so a
# name with a comma in quotes is counted from the end of the line.)
awk -F, '
  NR > 1 { worth[$(NF - 2)] += $(NF - 1) * $NF }
  END { for (c in worth) printf "%-10s %10.2f\n", c, worth[c] }
' samples/products.csv | sort
`,
  },
  {
    title: "Options, usage and errors",
    script: String.raw`#!/bin/bash
# A script that behaves like a real command. Try: bash script.sh -n 3 hello
set -euo pipefail

usage() {
  echo "usage: \${0##*/} [-n COUNT] WORD" >&2
  exit 2
}

count=1
while getopts n: option; do
  case $option in
    n) count=$OPTARG ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
[[ $# -eq 1 && $count =~ ^[0-9]+$ ]] || usage

for ((i = 1; i <= count; i++)); do
  echo "$i: $1"
done
`,
  },
  {
    title: "JSON from a web server",
    script: String.raw`#!/bin/bash
# Fetches orders from the machine's own web server and lists who hasn't paid.
curl -sf http://localhost:8080/orders.json |
  jq -r '.[] | select(.paid | not) | "\(.customer) still owes \(.total)"'
`,
  },
  {
    title: "Guess the number",
    script: String.raw`#!/bin/bash
number=$((RANDOM % 20 + 1))
echo "I'm thinking of a number from 1 to 20."
while read -r -p "Your guess: " guess; do
  if [[ ! $guess =~ ^[0-9]+$ ]]; then echo "A whole number, please."
  elif ((10#$guess < number)); then echo "Higher."
  elif ((10#$guess > number)); then echo "Lower."
  else
    echo "Yes, $number!"
    break
  fi
done
`,
  },
].map((e) => ({ ...e, script: e.script.replaceAll("\\${", "${") }));
