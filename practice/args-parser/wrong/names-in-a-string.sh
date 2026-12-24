cat > ~/join.sh <<'EOF'
#!/bin/bash
die() { echo "$1" >&2; exit 2; }
output="" verbose="" files=()
while [ $# -gt 0 ]; do
  case $1 in
    -o) [ $# -ge 2 ] || die "-o needs a name"; output=$2; shift ;;
    --output=*) output=${1#*=} ;;
    -v) verbose=1 ;;
    --) shift; names="$names $*"; break ;;
    -*) die "Unknown option: $1" ;;
    *) names="$names $1" ;;
  esac
  shift
done
files=($names)
[ ${#files[@]} -gt 0 ] || die "No files"
for f in "${files[@]}"; do [ -r "$f" ] || die "Cannot read $f"; done
[ -z "$output" ] || exec > "$output"
for f in "${files[@]}"; do [ -z "$verbose" ] || echo "Adding $f" >&2; cat -- "$f"; done
EOF
