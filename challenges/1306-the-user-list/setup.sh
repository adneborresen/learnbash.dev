# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
# 11 people with learner. Programs that look like people: frank, scanner, backup. Above 60000:
# sensors, displays and nobody.
cat >> /etc/passwd <<'EOF'
postgres:x:70:70:PostgreSQL database:/var/lib/postgresql:/bin/bash
www:x:82:82:Web server:/srv/www:/sbin/nologin
farhad:x:1006:1006:Farhad Rezaei:/home/farhad:/bin/bash
frank:x:995:995:Franking machine:/home/frank:/bin/bash
chiara:x:1003:1003:Chiara Moretti:/home/chiara:/bin/bash
sensors:x:61184:61184:Temperature in the cold store:/var/empty:/sbin/nologin
gwen:x:1010:1010:Gwen Pritchard, on leave until June:/home/gwen:/sbin/nologin
backup:x:997:1100:Backup at night:/home/backup:/bin/bash
aroha:x:1001:1001:Aroha Ngata:/home/aroha:/bin/bash
hamza:x:1012:1012:Hamza Yilmaz:/srv/photos/hamza:/bin/bash
jun:x:10001:10001:Jun Watanabe, Osaka office:/home/jun:/bin/bash
scanner:x:996:996:Scanner in the hall:/home/scanner:/bin/sh
duc:x:1004:1004:Pham Minh Duc:/home/duc:/bin/bash
displays:x:61185:61185:Displays in the shop window:/var/empty:/sbin/nologin
ilse:x:1007:1007:Ilse Brandt:/home/ilse:/bin/sh
esi:x:1005:1005:Esi Boateng:/home/esi:/bin/bash
mailer:x:994:994:Newsletter program:/var/spool/mailer:/sbin/nologin
bartosz:x:1002:1002:Bartosz Zielinski:/home/bartosz:/bin/bash
EOF
awk -F : '$3 >= 1000 && $3 != 65534 && $1 != "learner" { print $1 ":x:" $4 ":" }' /etc/passwd >> /etc/group
# The story and the checker say 37. If the image gets another account, change them.
[ "$(wc -l < /etc/passwd)" -eq 37 ]
