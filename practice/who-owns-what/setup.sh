# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
allow_sudo
printf 'shop:x:1100:priya,tomasz\n' >> /etc/group
printf 'priya:x:1001:1001::/home/priya:/bin/bash\ntomasz:x:1002:1002::/home/tomasz:/bin/bash\n' >> /etc/passwd
printf 'priya:x:1001:\ntomasz:x:1002:\n' >> /etc/group
mkdir -p /srv/shop/{photos,letters,reports}
cd /srv/shop || exit 1
# 1007 was Jonas.
jonas=(photos/mug.jpg "photos/blue mug.jpg" letters/january.txt "letters/to the bank.txt" reports/2026.txt prices.csv .notes)
tomasz=(photos/logo.svg reports/2025.txt)
for file in "${jonas[@]}" "${tomasz[@]}" catalogue.txt contract.txt orders.csv; do printf '%s\n' "${file##*/}" > "$file"; done
chmod 664 "${jonas[@]}" "${tomasz[@]}" catalogue.txt orders.csv
chmod 600 letters/*
chmod 775 photos reports
chmod 700 letters
chown 1007:shop photos letters "${jonas[@]}"
chown tomasz:shop reports "${tomasz[@]}"
chown priya:shop catalogue.txt
chown learner:shop orders.csv
chown root:shop contract.txt .
mkdir -p "$EXPECTED"
find . -printf '%u:%g %p\n' | sed 's/^1007:/priya:/' > "$EXPECTED/owners"
