# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
allow_sudo
cat >> /etc/passwd <<'EOF'
labelprinter:x:998:998:Label printer:/nonexistent:/sbin/nologin
ikram:x:1001:1001:Ikram Haddad:/home/ikram:/bin/bash
EOF
cat >> /etc/group <<'EOF'
labelprinter:x:998:
ikram:x:1001:
printing:x:1101:labelprinter
EOF
cd /srv || exit 1
umask 027
mkdir -p labels/{jam,tea}/2027 invoices "$EXPECTED"
printf 'red #b3202c\ngreen #3f7d3a\n' > labels/.colours
printf 'drawing: strawberry\n' > labels/jam/strawberry.svg
printf 'drawing: quince\n' > labels/jam/quince.svg
printf 'drawing: cherry and plum\n' > "labels/jam/2027/cherry and plum.svg"
printf 'drawing: mint\n' > labels/tea/mint.svg
printf 'drawing: rooibos\n' > labels/tea/2027/rooibos.svg
printf 'paper size 100 x 60 mm\n' > labels/paper.txt
printf 'invoice 2026-0412\n' > invoices/2026-0412.txt
cp -a labels "$EXPECTED/labels"
find labels -printf '%m %p\n' | sort > "$EXPECTED/permissions"
