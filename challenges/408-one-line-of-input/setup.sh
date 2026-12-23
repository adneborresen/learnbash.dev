# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > pickup.sh <<'EOF'
#!/bin/bash
# Reads customers' names from its input, one per line, until the input ends.
# Then prints every name with its pick-up code.
mapfile -t names
for name in "${names[@]}"; do
  code=0
  for ((i = 0; i < ${#name}; i++)); do
    printf -v letter '%d' "'${name:i:1}"
    code=$(((code * 31 + letter) % 900000))
  done
  echo "$name = $((code + 100000))"
done
EOF
chmod 755 pickup.sh
cat > today.txt <<'EOF'
Mustafa Kaya
Thandiwe van Wyk
Elena Popescu
Thandeka van der Merwe
Hugo Laurent
Siti Rahman
EOF
fix_owner
