cat > ~/run-tests.sh <<'EOF'
#!/bin/bash
[ $# -gt 0 ] || { echo "Which files?" >&2; exit 2; }
total=0
bad=0
for f in "$@"; do
  names=$(grep '^test_.*() {$' "$f" | sed 's/() {$//')
  if [ -z "$names" ]; then echo "$f: nothing to test" >&2; exit 2; fi
  for t in $names; do
    ((total++))
    out=$( (source "$f"; $t) 2>&1 < /dev/null)
    if [ $? = 0 ]; then
      echo "ok: $t"
    else
      echo "FAILED: $t"
      echo "$out"
      ((bad++))
    fi
  done
done
echo "Tests: $total, failed: $bad"
[ $bad = 0 ] || exit 1
EOF
chmod +x ~/run-tests.sh
