# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# The terminal the learner sees was started before this and keeps its good PATH.
mkdir tools
# Uses only what is built into Bash, so it works without any other command.
cat > tools/orders-today <<'EOF'
#!/bin/bash
# How many orders came in today?
mapfile -t orders < ~/tools/orders.txt
echo "Orders today: ${#orders[@]}"
EOF
cat > tools/orders.txt <<'EOF'
4711 Ada
4712 Tomasz
4713 Priya
4714 Ada
4715 Nikos
EOF
chmod 755 tools/orders-today
cat >> .bashrc <<'EOF'

# The shop's own commands: orders-today and friends
export PATH="$HOME/tools"

# Long list, newest files last
alias lt='ls -ltr'
EOF
keep tools/orders-today tools/orders.txt
fix_owner
