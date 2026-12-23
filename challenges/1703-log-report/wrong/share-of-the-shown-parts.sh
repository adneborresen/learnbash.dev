cat > ~/log-report.sh <<'EOF'
#!/bin/bash
# Which part of the shop has the most errors?
usage() {
  echo "Usage: $0 [-d DAY] [-n NUMBER] FILE" >&2
  exit 2
}

day=""
number=3
while getopts "d:n:" option; do
  case $option in
    d) day=$OPTARG ;;
    n) number=$OPTARG ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
[ $# -eq 1 ] || usage
[[ $number =~ ^[1-9][0-9]*$ ]] || usage
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then
  echo "$0: can't read $file" >&2
  exit 1
fi

# The lines that count: those of the day, or all of them.
chosen() {
  awk -v day="$day" 'day == "" || $1 == day' < "$file"
}

lines=$(chosen | wc -l)
errors=$(chosen | awk '$3 == "ERROR"' | wc -l)
echo "Errors: $errors of $lines lines"
errors=$(chosen | awk '$3 == "ERROR" { count[$4]++ } END { for (part in count) print count[part] }' | sort -nr | head -n "$number" | awk '{ sum += $1 } END { print sum }')

chosen |
  awk '$3 == "ERROR" { count[$4]++ } END { for (part in count) print count[part], part }' |
  sort -k 1,1nr -k 2 |
  head -n "$number" |
  awk -v errors="$errors" '{ printf "%-16s %5d %5.1f%%\n", $2, $1, 100 * $1 / errors }'
EOF
chmod +x ~/log-report.sh
