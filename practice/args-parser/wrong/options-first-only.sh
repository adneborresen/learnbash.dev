cat > ~/join.sh <<'EOF'
#!/bin/bash
die() { echo "$1" >&2; exit 2; }
output="" verbose="" files=()
while getopts 'vo:' opt; do
  case $opt in v) verbose=1 ;; o) output=$OPTARG ;; *) exit 2 ;; esac
done
shift $((OPTIND - 1))
files=("$@")
[ ${#files[@]} -gt 0 ] || die "No files"
for f in "${files[@]}"; do [ -r "$f" ] || die "Cannot read $f"; done
[ -z "$output" ] || exec > "$output"
for f in "${files[@]}"; do [ -z "$verbose" ] || echo "Adding $f" >&2; cat -- "$f"; done
EOF
