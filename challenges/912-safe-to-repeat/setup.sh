# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > settings.conf <<'EOF'
# Settings of this computer
language=pl
backup-printer=table-2
screen=bright
EOF
printf 'To: %%s\nFrom: The shop, Harbour Street 4\n' > address-label.txt
cat > prepare.sh <<'EOF'
#!/bin/bash
# Prepares a computer for the packing table.
set -e
mkdir ~/packing
mkdir ~/packing/slips
echo "printer=table-2" >> ~/settings.conf
cp ~/address-label.txt ~/packing/
echo "This computer is ready."
EOF
chmod 755 prepare.sh
keep address-label.txt
fix_owner
