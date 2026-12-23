awk -F : '{ count[$(NF-2)]++ } END { for (h in count) print count[h], h }' ~/access.log | sort -nr | head -n 1
