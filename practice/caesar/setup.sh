# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# The letter, moved by 7 places.
tr 'a-zA-Z' 'h-za-gH-ZA-G' > letter.txt <<'EOF'
Dear colleague,

the key to the tea room is in the blue teapot on the top shelf,
right behind the Assam. Back by 5, please: Zofia needs it too.

    Jakub

PS: 3 people know about this. Now it's 4.
EOF
cat > caesar.sh <<'EOF'
#!/bin/bash
# Usage: ./caesar.sh [-d] NUMBER < TEXT
EOF
chmod 755 caesar.sh
fix_owner
