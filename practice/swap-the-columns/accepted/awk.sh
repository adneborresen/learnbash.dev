awk -F ', ' 'NF == 2 { $0 = $2 " " $1 } { print }' contacts.txt > labels.txt
