find ~/receipts -type f -size +1M > ~/too-big.txt
find ~/receipts -type f | grep -vxFf ~/too-big.txt > ~/ready.txt
