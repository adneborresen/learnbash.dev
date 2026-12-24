cut -d ':' -f 2 ~/access.log | sort | uniq -c | sort -nr | head -n 1
