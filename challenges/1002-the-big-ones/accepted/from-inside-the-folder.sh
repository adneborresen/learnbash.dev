cd ~/receipts
find . -name '*.pdf' -size +1048576c > ../too-big.txt
find . -name '*.pdf' -size -1048576c | sort > ../ready.txt
