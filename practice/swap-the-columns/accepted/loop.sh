while IFS= read -r line; do case $line in *,*) echo "${line#*, } ${line%%, *}" ;; *) echo "$line" ;; esac; done < contacts.txt > labels.txt
