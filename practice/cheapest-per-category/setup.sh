# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
{
  printf '{\n  "status": "ok",\n  "count": 16,\n  "products": [\n'
  separator=""
  while IFS='|' read -r id category price available name; do
    printf '%s    { "id": %s, "name": "%s", "category": "%s", "price": "%s", "available": %s }' \
      "$separator" "$id" "$name" "$category" "$price" "$available"
    separator=$',\n'
  done
  printf '\n  ]\n}\n'
} > products.json <<'EOF'
101|mugs|12.50|true|Mug, white
102|tea pots|100.00|true|Tea pot Fjord, 2 litres
103|bowls|14.00|true|Bowl, blue
104|mugs|9.50|true|Mug, small
105|cups|4.20|true|Egg cup
106|mugs|10.50|true|Mug, large
107|aprons|19.00|false|Apron, striped
108|tea pots|38.90|true|Tea pot Oda
109|mugs|7.95|false|Mug with a tiny fault
110|bowls|22.00|true|Salad bowl
111|cups|16.00|true|Cup with saucer
112|gift cards|25.00|true|Gift card
113|tea pots|9.00|false|Lid for tea pot Oda
114|bowls|8.75|true|Bowl for the cat
115|cups|11.40|true|Cup, sea green
116|bowls|110.00|true|Bowls, set of 12
EOF
keep products.json
printf '%s\t%s\t%s\n' bowls "Bowl for the cat" 8.75 cups "Egg cup" 4.20 "gift cards" "Gift card" 25.00 \
  mugs "Mug, small" 9.50 "tea pots" "Tea pot Oda" 38.90 > "$EXPECTED/cheapest.tsv"
fix_owner
