find ~/receipts -type f -size +1M > ~/too-big.txt
find ~/receipts -type f -size -1M > ~/ready.txt
