awk -F ', ' '{ print $2, $1 }' contacts.txt > labels.txt
