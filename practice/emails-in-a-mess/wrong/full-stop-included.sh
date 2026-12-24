grep -rhoE '[A-Za-z0-9._+-]+@[A-Za-z0-9.-]+' ~/notes | tr 'A-Z' 'a-z' | sort -u > ~/addresses.txt
