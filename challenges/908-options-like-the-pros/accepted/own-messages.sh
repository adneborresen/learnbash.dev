cat > ~/label.sh <<'EOF'
#!/bin/bash
usage="Usage: ./label.sh [-u] [-n COPIES] TEXT"
n=1 u=
while getopts :n:u opt
do
  case "$opt" in
    n) n="$OPTARG" ;;
    u) u=1 ;;
    :) echo "-$OPTARG needs a number" >&2; echo "$usage" >&2; exit 2 ;;
    \?) echo "I don't know -$OPTARG" >&2; echo "$usage" >&2; exit 2 ;;
  esac
done
text=${!OPTIND}
[ -n "$text" ] || { echo "$usage" >&2; exit 2; }
[ -z "$u" ] || text=${text^^}
while [ "$n" -gt 0 ]; do printf '[ %s ]\n' "$text"; n=$((n - 1)); done
EOF
