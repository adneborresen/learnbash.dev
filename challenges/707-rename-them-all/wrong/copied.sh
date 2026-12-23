cd ~/sales
for file in *.txt; do cp "$file" "${file%.txt}.csv"; done
