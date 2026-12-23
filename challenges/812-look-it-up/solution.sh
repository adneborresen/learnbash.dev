cat > ~/dial.sh <<'EOF'
#!/bin/bash
# Prints the code to dial for a country: dial.sh COUNTRY
declare -A codes
codes[Norway]=47
codes[Kenya]=254
codes[Japan]=81
codes[Peru]=51
codes["New Zealand"]=64
codes["South Africa"]=27

if [[ -z ${codes[$1]} ]]; then
  echo "No code for $1" >&2
  exit 1
fi
echo "+${codes[$1]}"
EOF
./dial.sh Kenya
./dial.sh "South Africa"
./dial.sh Atlantis
