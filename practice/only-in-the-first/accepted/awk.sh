awk 'NR == FNR { there[$0]; next } !($0 in there)' warehouse.txt website.txt > sold-out.txt
