cat > ~/run-tests.sh <<'EOF'
#!/bin/bash
count=0
problems=()
[ -n "$1" ] || { echo "Which file?" >&2; exit 2; }
for file; do
  [ -r "$file" ] || { echo "Can't read $file" >&2; exit 2; }
  tests=$(source "$file" > /dev/null 2>&1; declare -F | awk '{ print $3 }' | grep '^test_')
  [ -n "$tests" ] || { echo "No tests in $file" >&2; exit 2; }
  for t in $tests; do
    count=$((count + 1))
    text=$(
      exec 2>&1
      . "$file"
      $t
    )
    if [ $? -eq 0 ]; then
      echo "ok: $t"
    else
      problems+=("$t")
      echo "FAILED: $t"
      [[ $text ]] && echo "$text"
    fi
  done
done
echo "Tests: $count, failed: ${#problems[@]}"
exit $(( ${#problems[@]} > 0 ))
EOF
chmod +x ~/run-tests.sh
