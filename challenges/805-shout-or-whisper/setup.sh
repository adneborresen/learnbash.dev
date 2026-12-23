# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir aprons
echo "Chest 92 cm, length 80 cm" > aprons/s.txt
echo "Chest 100 cm, length 84 cm" > aprons/m.txt
echo "Chest 112 cm, length 88 cm" > aprons/l.txt
echo "Chest 124 cm, length 92 cm" > aprons/xl.txt
cat > apron.sh <<'EOF'
#!/bin/bash
# Prints the measurements of an apron: apron.sh SIZE
if [ ! -f ~/aprons/"$1.txt" ]; then
  echo "No apron in size $1" >&2
  exit 1
fi
echo "Size $1"
cat ~/aprons/"$1.txt"
EOF
chmod 755 apron.sh
keep aprons/s.txt aprons/m.txt aprons/l.txt aprons/xl.txt
fix_owner
