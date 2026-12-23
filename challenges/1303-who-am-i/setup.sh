# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cat >> /etc/passwd <<'EOF'
bruno:x:1001:1001:Bruno Tavares:/home/bruno:/bin/bash
ngozi:x:1002:1002:Ngozi Eze:/home/ngozi:/bin/bash
tamar:x:1003:1003:Tamar Gelashvili:/home/tamar:/bin/bash
EOF
# Tamar is in stock (her old job) and buying, but not in contracts.
cat >> /etc/group <<'EOF'
bruno:x:1001:
ngozi:x:1002:
tamar:x:1003:
stock:x:1101:bruno,tamar
calendar:x:1102:tamar,ngozi,bruno
printing:x:1103:bruno,ngozi,tamar
contracts:x:1104:ngozi
buying:x:1105:ngozi,tamar
vans:x:1106:bruno
EOF
cd /srv || exit 1
mkdir calendar delivery-notes orders shelves suppliers trips
echo "Closed on 1 January" > calendar/2027.txt
chgrp calendar calendar
chgrp stock delivery-notes shelves
chgrp buying orders
chgrp contracts suppliers
chgrp vans trips
chmod 770 calendar delivery-notes orders shelves suppliers trips
