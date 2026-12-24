awk -F ';' 'NR > 1 { sum[$2] += $3 } END { for (shop in sum) printf "%s;%.2f\n", shop, sum[shop] / 30 }' sales.csv | sort > averages.txt
