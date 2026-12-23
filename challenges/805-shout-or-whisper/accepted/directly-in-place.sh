cat > ~/customs.sh <<'EOF'
#!/bin/bash
if [ -f ~/customs/"${1,,}".txt ]; then
  echo "Customs note for ${1^^}"
  cat ~/customs/"${1,,}".txt
else
  echo "No note for ${1^^}" >&2
  exit 1
fi
EOF
