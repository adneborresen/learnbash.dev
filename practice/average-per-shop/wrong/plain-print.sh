awk -F ';' 'NR > 1 { sum[$2] += $3; days[$2]++ } END { for (shop in sum) print shop ";" sum[shop] / days[shop] }' sales.csv | sort > averages.txt
