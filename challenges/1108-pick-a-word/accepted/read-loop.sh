while read -r _ name time _; do echo "$time $name"; done < clock.txt > arrivals.txt
