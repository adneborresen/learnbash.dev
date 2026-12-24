# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > codes.txt <<'EOF'
spring-24
WELCOME10
Jazz-and-Tea
friend-of-amina
NewYork-Quilt
SUMMER_SALE_15
thank-you-2x
Bookfair-Oslo
quizNight_7
kettle5off
Vip-Zubair
FREESHIP
lucky-13
Moving-House
exchange_WEEK
hello-Bamboo
Junk-Drawer-20
SORRY-LATE-PARCEL
press-pack-3
Gift4Teachers
EOF
keep codes.txt
tr '[:lower:]' '[:upper:]' < codes.txt > "$EXPECTED/codes-upper.txt"
fix_owner
