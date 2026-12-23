# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
allow_sudo
cat >> /etc/passwd <<'EOF'
mina:x:1001:1001:Mina Petrova:/home/mina:/bin/bash
oscar:x:1002:1002:Oscar Lindahl:/home/oscar:/bin/bash
tevita:x:1003:1003:Tevita Fonua:/home/tevita:/bin/bash
EOF
cat >> /etc/group <<'EOF'
mina:x:1001:
oscar:x:1002:
tevita:x:1003:
drivers:x:1101:mina,oscar,tevita
EOF
mkdir -p /srv/routes "$EXPECTED"
cd /srv/routes || exit 1
umask 027
printf 'Mill Lane: roadworks until Friday, go round by the school.\n' > mill-lane.txt
printf 'Harbour: the gate opens at 8, ring twice.\n' > harbour.txt
printf 'Number 14: large dog, very friendly.\n' > "hill road.txt"
printf 'Bridge closed for lorries over 3.5 t.\n' > bridge.txt
cat -- *.txt > "$EXPECTED/notes"
chown mina:drivers mill-lane.txt
chown oscar:drivers harbour.txt
chown mina:mina "hill road.txt"
chown tevita:tevita bridge.txt
chgrp drivers .
chmod 770 .
