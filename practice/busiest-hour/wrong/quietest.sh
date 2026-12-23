cut -d '[' -f 2 ~/access.log | cut -d ':' -f 2 | uniq -c | sort -n | head -n 1
