# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
allow_sudo
mkdir -p /etc/alarm "$EXPECTED"
cat > /etc/alarm/closed-days <<'EOF'
# The alarm in the warehouse stays on all day on these dates.
# One date per line, year first.
2026-12-24
2026-12-25
2026-12-26
2027-01-01
EOF
cp /etc/alarm/closed-days "$EXPECTED/before"
{ cat /etc/alarm/closed-days; echo 2027-01-02; } > "$EXPECTED/after"
chmod 640 /etc/alarm/closed-days
