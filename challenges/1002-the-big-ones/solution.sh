find ~/receipts -type f -size +1M > ~/too-big.txt
find ~/receipts -type f -size -1024k > ~/ready.txt
wc -l ~/too-big.txt ~/ready.txt
