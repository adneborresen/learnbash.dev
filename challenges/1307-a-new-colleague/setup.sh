# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
allow_sudo
cat >> /etc/passwd <<'EOF'
oscar:x:1001:1001:Oscar Lindahl:/home/oscar:/bin/bash
esi:x:1002:1002:Esi Boateng:/home/esi:/bin/bash
EOF
cat >> /etc/group <<'EOF'
oscar:x:1001:
esi:x:1002:
stock:x:1101:oscar
vans:x:1102:oscar
service:x:1103:esi
EOF
mkdir /home/{oscar,esi}
chown oscar:oscar /home/oscar
chown esi:esi /home/esi
mkdir -p /srv/{stock,vans,service}
chgrp stock /srv/stock
chgrp vans /srv/vans
chgrp service /srv/service
chmod 770 /srv/{stock,vans,service}
