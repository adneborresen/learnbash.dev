cd ~/sales
for f in *.txt; do cp "$f" "${f%.txt}.csv" && rm "$f"; done
