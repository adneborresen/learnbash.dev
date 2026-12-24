while read -r line; do echo "${line##* }"; done < packed.txt > packers.txt
