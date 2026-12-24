cat > ~/run-tests.sh <<'EOF'
#!/bin/bash
# Runs all functions called test_... in some files: run-tests.sh FILE...
stop() {
  echo "$1" >&2
  exit 2
}
[ $# -gt 0 ] || stop "Usage: $0 FILE..."

tests=0
failed=0

# run_test FILE NAME: runs one test in a shell of its own.
run_test() {
  local output
  tests=$((tests + 1))
  if output=$({ source "$1"; "$2"; } 2>&1 < /dev/null); then
    echo "ok: $2"
    printf '%s\n' "$output"
  else
    echo "FAILED: $2"
    [ -z "$output" ] || printf '%s\n' "$output"
    failed=$((failed + 1))
  fi
}

for file in "$@"; do
  [ -f "$file" ] || stop "There is no file $file."
  mapfile -t names < <(grep -oE '^test_[A-Za-z0-9_]+ *\(\)' "$file" | tr -d ' ()')
  [ ${#names[@]} -gt 0 ] || stop "There are no tests in $file."
  for name in "${names[@]}"; do
    run_test "$file" "$name"
  done
done

echo "Tests: $tests, failed: $failed"
[ "$failed" -eq 0 ]
EOF
chmod +x ~/run-tests.sh
