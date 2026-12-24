cat > ~/dial.sh <<'EOF'
#!/bin/bash
declare -A codes
codes[Norway]=47
codes[Kenya]=254
codes[Japan]=81
codes[Peru]=51
codes["New Zealand"]=64
codes["South Africa"]=27
echo "+${codes[$1]:-47}"
EOF
