# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# code:product:sold:price. No two products have sold the same number.
cat > sales.txt <<'EOF'
5104:Enamel mug, 300 ml:87:9.50
5111:Candle, set of 6:9:14.00
5118:Linen apron:31:28.90
5120:Reading lamp:12:49.00
5127:Tea towel, pack of 3:240:16.50
5133:Bamboo tray:64:22.00
5139:Notebook, 200 pages:1050:7.20
5142:Wall clock 40 cm:8:59.00
5150:Glass jar 1 litre:125:6.80
5156:Door mat:41:24.50
5163:Cork board 60 x 90:5:35.00
5169:Pencil case:100:11.90
5174:Wool socks, 2 pairs:210:18.00
5181:Umbrella:27:32.00
5188:Lunch box:96:15.40
5195:Desk organiser:19:26.00
5202:Cotton bag:73:5.50
5209:Photo frame 13 x 18:3:12.30
EOF
keep sales.txt
sort -t : -k 3 -nr sales.txt > "$EXPECTED/ranking.txt"
fix_owner
