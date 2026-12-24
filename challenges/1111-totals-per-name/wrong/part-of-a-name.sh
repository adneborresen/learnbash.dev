for name in $(awk '{ print $3 }' ~/coffee.txt | sort -u); do echo "$name $(grep "$name" ~/coffee.txt | awk '{ n += $4 } END { print n }')"; done > ~/cups.txt
