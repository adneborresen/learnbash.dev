find ~/receipts -type f -size +1M -printf '%f\n' > ~/too-big.txt
find ~/receipts -type f -size -1024k -printf '%f\n' > ~/ready.txt
