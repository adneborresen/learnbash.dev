cd ~/sales
for file in *.txt; do echo mv "$file" "${file%.txt}.csv"; done
for file in *.txt; do mv "$file" "${file%.txt}.csv"; done
ls
