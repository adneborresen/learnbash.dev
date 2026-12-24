# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf '%s\n' 5 1 6 4 4 8 7 > game.txt
cat > tictactoe.sh <<'EOF'
#!/bin/bash
# Usage: ./tictactoe.sh < MOVES   (one number from 1 to 9 per line)
EOF
chmod 755 tictactoe.sh
fix_owner
