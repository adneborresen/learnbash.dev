sed -i -e 's/ > ~.*//' -e 's/^done$/done > ~\/workload.txt\nsort -nr ~\/workload.txt > ~\/workload.txt/' ~/workload.sh
