while IFS=';' read -r item room year value; do [[ $room == "Hall A" ]] && (( value >= 1500 )) && echo "$item;$room;$year;$value"; done < ~/inventory.txt > ~/damage.txt
