awk 'length > max { max = length; line = NR } END { print line }' ~/descriptions.txt
