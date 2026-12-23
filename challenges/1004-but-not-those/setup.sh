# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p texts/{home/archive,products/{archive,kitchen/archive,textiles},help/{archive,business},about} "$EXPECTED"
awk '{ print "Text of the page " $0 > ("texts/" $0) }' <<'EOF'
home/opening-hours.txt
home/welcome.txt
home/welcome-draft.txt
home/archive/opening-hours-2023.txt
home/archive/welcome-2023.txt
products/lamps.txt
products/lamps-draft.txt
products/shelves.txt
products/archive/fans.txt
products/archive/garden-chairs.txt
products/kitchen/mugs.txt
products/kitchen/pans.txt
products/kitchen/archive/fondue-draft.txt
products/kitchen/archive/fondue.txt
products/textiles/blankets.txt
products/textiles/cushions-draft.txt
help/delivery.txt
help/returns.txt
help/returns-draft.txt
help/archive/fax-orders.txt
help/archive/returns-2022.txt
help/business/invoices.txt
about/our-photo-archive.txt
about/team.txt
EOF
cat > "$EXPECTED/wanted.txt" <<'EOF'
about/our-photo-archive.txt
about/team.txt
help/business/invoices.txt
help/delivery.txt
help/returns.txt
home/opening-hours.txt
home/welcome.txt
products/kitchen/mugs.txt
products/kitchen/pans.txt
products/lamps.txt
products/shelves.txt
products/textiles/blankets.txt
EOF
fix_owner
