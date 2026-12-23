grep -rhoE '[A-Za-z0-9._+-]+@[A-Za-z0-9.-]+\.[A-Za-z]+' ~/notes | tr 'A-Z' 'a-z' | sort -u > ~/addresses.txt
cat ~/addresses.txt
