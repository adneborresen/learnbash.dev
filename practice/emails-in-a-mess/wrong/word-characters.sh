grep -rhoE '\w+@\w+\.\w+' ~/notes | tr 'A-Z' 'a-z' | sort -u > ~/addresses.txt
