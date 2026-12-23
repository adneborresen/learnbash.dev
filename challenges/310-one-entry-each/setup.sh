# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# date,supplier,item,amount. Two suppliers appear only once, two have similar names.
cat > purchases.txt <<'EOF'
2026-07-02,Oda Ceramics,mugs,840.00
2026-07-03,Oda Ceramics,plates,1260.00
2026-07-09,Berg & Sons,shelves,2310.00
2026-07-14,Kowalski Print,flyers,310.50
2026-07-15,Kowalski Print,labels,95.20
2026-07-21,Santos Linen,tea towels,725.00
2026-07-28,Oda Ceramics,mugs,840.00
2026-08-04,Harbour Paper,boxes,412.00
2026-08-05,Harbour Paper,packing tape,88.00
2026-08-06,Harbour Paper,boxes,412.00
2026-08-11,Berg & Daughters,picture frames,560.00
2026-08-13,Berg & Sons,coat racks,1180.00
2026-08-19,Lindgren Glass,vases,990.00
2026-08-27,Santos Linen,aprons,438.00
2026-09-01,Kowalski Print,catalogue,2050.00
2026-09-03,Thistle Wool,blankets,1675.00
2026-09-08,Lindgren Glass,jars,360.00
2026-09-10,Lindgren Glass,vases,990.00
2026-09-16,Harbour Paper,envelopes,64.80
2026-09-17,Nilgiri Tea Estate,green tea,520.00
2026-09-24,Oda Ceramics,bowls,1105.00
2026-10-01,Berg & Sons,shelves,2310.00
2026-10-06,Thistle Wool,scarves,890.00
2026-10-07,Thistle Wool,blankets,1675.00
2026-10-15,Santos Linen,tea towels,725.00
2026-10-20,Harbour Paper,boxes,412.00
2026-10-29,Oda Ceramics,plates,1260.00
2026-11-03,Kowalski Print,gift cards,275.00
2026-11-12,Lindgren Glass,candle holders,615.00
2026-11-24,Santos Linen,napkins,302.40
EOF
keep purchases.txt
cut -d , -f 2 purchases.txt | sort -u > "$EXPECTED/suppliers.txt"
fix_owner
