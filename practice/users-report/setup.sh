# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > office.passwd <<'EOF'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
mail:x:8:8:mail:/var/mail:/usr/sbin/nologin
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
postgres:x:112:118:PostgreSQL administrator,,,:/var/lib/postgresql:/bin/bash
zofia:x:1000:1000:Zofia Nowak,,,:/home/zofia:/bin/bash
jakub:x:1001:1001:Jakub Wrona,,,:/home/jakub:/usr/bin/fish
scanner:x:1002:1002:Scanner in the hall:/srv/scans:/usr/sbin/nologin
ada:x:10001:10001:Ada Okafor (Lisbon):/home/ada:/bin/bash
marek:x:1003:1003:Marek, left in May:/home/marek:/bin/false
priya:x:1010:1010::/home/priya:
shopd:x:998:998:The shop's server:/opt/shop:/bin/sh
falk:x:1005:1005:Falk, asked for nologin in his absence:/home/falk:/bin/zsh
nobody:x:65534:65534:nobody:/nonexistent:/usr/sbin/nologin
EOF
cat > users.sh <<'EOF'
#!/bin/bash
# Usage: ./users.sh [FILE]
EOF
chmod 755 users.sh
fix_owner
