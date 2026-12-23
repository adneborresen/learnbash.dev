cat > ~/delivery-times.sh <<'EOF'
#!/bin/bash
missing=()
for supplier in lund rossi tanaka okafor; do
  timeout -k 1 3 "$HOME/ask-supplier.sh" "$supplier" && continue
  status=$?
  missing+=("$supplier")
  if (( status == 124 || status == 137 )); then
    echo "$supplier: no answer" >&2
  else
    echo "$supplier: failed" >&2
  fi
done
[ ${#missing[@]} -eq 0 ]
EOF
