cat > ~/customs.sh <<'EOF'
#!/bin/bash
# Prints the customs note for a country: customs.sh CODE
upper=${1^^}
lower=${1,,}
if [ ! -f ~/customs/"$lower.txt" ]; then
  echo "No note for $upper" >&2
  exit 1
fi
echo "Customs note for $upper"
cat ~/customs/"$lower.txt"
EOF
./customs.sh NO
./customs.sh no
./customs.sh jp
