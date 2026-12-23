# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > badges.txt <<'EOF'
badge 1187 Per Lund
badge 2041 Noor Haddad
badge 2043 Chidi Eze
badge 3310 Mei Chen
badge 3318 Rosa Vidal
EOF
printf '3310\n1187\n2999\n2041\n' > door-log.txt
cat > door.sh <<'EOF'
#!/bin/bash
grep "badge $1 " ~/badges.txt
echo "$1" >> ~/door-log.txt
echo "Door open."
EOF
chmod 755 door.sh
keep badges.txt
fix_owner
