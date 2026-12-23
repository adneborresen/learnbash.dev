cat > ~/log-report.sh <<'EOF'
#!/bin/bash
usage() { echo "Usage: ./log-report.sh [-d DAY] [-n NUMBER] FILE" >&2; exit 2; }
n=3
day='.*'
while getopts d:n: opt; do
  case $opt in
    n) n=$OPTARG ;;
    d) day=$OPTARG ;;
    ?) usage ;;
  esac
done
shift $((OPTIND - 1))
(( $# == 1 )) || usage
case $n in "" | *[!0-9]* | 0) usage ;; esac
if [ ! -r "$1" ]; then echo "Can't read '$1'" >&2; exit 1; fi

lines=$(mktemp)
trap 'rm "$lines"' EXIT
grep "^$day " "$1" > "$lines"
errors=$(cut -d ' ' -f 3 "$lines" | grep -cx ERROR)
echo "Errors: $errors of $(wc -l < "$lines") lines"
cut -d ' ' -f 3,4 "$lines" | grep '^ERROR ' | sort | uniq -c | sort -k 1,1nr -k 3 | head -n "$n" |
  while read -r count _ part; do
    printf '%-16s %5d %5s%%\n' "$part" "$count" "$(awk -v c="$count" -v e="$errors" 'BEGIN { printf "%.1f", c / e * 100 }')"
  done
EOF
chmod +x ~/log-report.sh
