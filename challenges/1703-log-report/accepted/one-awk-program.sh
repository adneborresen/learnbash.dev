cat > ~/log-report.sh <<'EOF'
#!/bin/bash
set -euo pipefail
usage() { echo "Usage: ./log-report.sh [-d DAY] [-n NUMBER] FILE" >&2; exit 2; }
d= n=3
while getopts :d:n: o; do
  case $o in d) d=$OPTARG ;; n) n=$OPTARG ;; *) usage ;; esac
done
shift $((OPTIND - 1))
[[ $# == 1 && $n != *[!0-9]* ]] && (( n > 0 )) || usage
[ -r "$1" ] || { echo "$1: no such log" >&2; exit 1; }

report=$(mktemp)
trap 'rm -f "$report"' EXIT
awk -v d="$d" '
  d && $1 != d { next }
  { all++ }
  $3 == "ERROR" { e++; c[$4]++ }
  END {
    printf "Errors: %d of %d lines\n", e, all
    for (p in c) printf "%-16s %5d %5.1f%%\n", p, c[p], c[p] / e * 100
  }' "$1" > "$report"
head -n 1 "$report"
tail -n +2 "$report" | sort -k2,2nr -k1,1 | sed -n "1,${n}p"
EOF
chmod +x ~/log-report.sh
