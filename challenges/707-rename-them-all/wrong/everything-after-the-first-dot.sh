cd ~/sales
for file in *.txt; do mv "$file" "${file%%.*}.csv"; done
