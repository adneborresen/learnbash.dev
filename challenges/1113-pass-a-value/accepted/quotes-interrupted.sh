sed -i "s/^awk.*/awk -F ';' '\$3 == \"'\"\$1\"'\"' ~\/deliveries.txt/" ~/stops.sh
cat ~/stops.sh
