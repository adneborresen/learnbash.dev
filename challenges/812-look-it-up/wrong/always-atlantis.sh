cat > ~/dial.sh <<'EOF'
#!/bin/bash
declare -A codes
codes[Norway]=47
codes[Kenya]=254
codes[Japan]=81
codes[Peru]=51
codes["New Zealand"]=64
codes["South Africa"]=27
if [[ -z ${codes[$1]} ]]; then
  echo "No code for Atlantis" >&2
  exit 1
fi
echo "+${codes[$1]}"
EOF
