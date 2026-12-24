cat > ~/run-tests.sh <<'EOF'
#!/bin/bash
set -u
if (( $# == 0 )); then echo "usage: ${0##*/} FILE..." >&2; exit 2; fi
log=$(mktemp)
trap 'rm -f "$log"' EXIT

for file in "$@"; do
  if ! grep -q '^test_.*()' -- "$file"; then
    echo "$file: no tests found" >&2
    exit 2
  fi
done

bad=0 all=0
while IFS=: read -r file name; do
  all=$((all + 1))
  if bash -c 'source "$1"; "$2"' test "$file" "$name" > "$log" 2>&1 < /dev/null; then
    printf 'ok: %s\n' "$name"
  else
    printf 'FAILED: %s\n' "$name"
    cat "$log"
    bad=$((bad + 1))
  fi
done < <(for file in "$@"; do sed -nE "s/^(test_[a-zA-Z0-9_]*) *\(\).*/\1/p" "$file" | awk -v file="$file" '{ print file ":" $0 }'; done)
echo "Tests: $all, failed: $bad"
if (( bad > 0 )); then exit 1; fi
EOF
chmod +x ~/run-tests.sh
