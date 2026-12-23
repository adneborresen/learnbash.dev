# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf 'How we make tea\n\n' > intro.txt
printf '1. Warm the pot.\n2. One spoon for each cup.\n' > "part 1.txt"
printf '3. Boiling water, four minutes.\n4. Milk last. Or first. We have stopped arguing.\n' > "part 2.txt"
printf 'A file with an awkward name\n' > ./-v
cat > join.sh <<'EOF'
#!/bin/bash
# Usage: ./join.sh [-v] [-o FILE | --output=FILE] [--] FILE...
EOF
chmod 755 join.sh
fix_owner
