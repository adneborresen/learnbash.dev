cat > ~/run-tests.sh <<'EOF'
#!/bin/bash
[ $# -gt 0 ] || { echo "Usage: $0 FILE..." >&2; exit 2; }
tests=0
failed=0
for file in "$@"; do
  grep -q '^test_.*()' "$file" || { echo "No tests in $file" >&2; exit 2; }
  while read -r name; do
    tests=$((tests + 1))
    if output=$(source "$file"; "$name" 2>&1); then
      echo "ok: $name"
    else
      echo "FAILED: $name"
      echo "$output"
      failed=$((failed + 1))
    fi
  done < <(grep -oE '^test_[a-z0-9_]+\(\)' "$file" | tr -d '()')
done
echo "Tests: $tests, failed: $failed"
if (( failed > 0 )); then exit 1; fi
EOF
chmod +x ~/run-tests.sh
