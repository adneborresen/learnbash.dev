cat > ~/dial.sh <<'EOF'
#!/bin/bash
declare -A codes=(
  [Norway]=47 [Kenya]=254 [Japan]=81 [Peru]=51
  ["New Zealand"]=64 ["South Africa"]=27
)
code=${codes[$1]:-}
[[ -n $code ]] || { echo "No code for $1" >&2; exit 1; }
echo "+$code"
EOF
