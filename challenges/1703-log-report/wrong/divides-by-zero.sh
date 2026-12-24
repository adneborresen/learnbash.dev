cat > ~/log-report.sh <<'EOF'
#!/bin/bash
usage() { echo "Usage: $0 [-d DAY] [-n NUMBER] FILE" >&2; exit 2; }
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
if [ $# -ne 1 ] || ! grep -qE '^[1-9][0-9]*$' <<< "$number"; then usage; fi
[ -r "$1" ] || { echo "Can't read $1" >&2; exit 1; }
awk -v day="$day" -v number="$number" '
  day == "" || $1 == day {
    lines++
    if ($3 == "ERROR") { errors++; count[$4]++ }
  }
  END {
    printf "Errors: %d of %d lines\n", errors, lines
    left = 100 / errors
    for (part in count) printf "%-16s %5d %5.1f%%\n", part, count[part], count[part] * left | "sort -k 2,2nr -k 1,1 | head -n " number
  }' "$1"
EOF
chmod +x ~/log-report.sh
