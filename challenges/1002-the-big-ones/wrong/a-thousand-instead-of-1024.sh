find ~/receipts -type f -size +1000k > ~/too-big.txt
find ~/receipts -type f -size -1000k > ~/ready.txt
