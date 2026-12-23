ls -l ~/receipts/*/*.pdf
find ~/receipts/0[1-4]-* -maxdepth 1 -type f -size +1M > ~/too-big.txt
find ~/receipts/0[1-4]-* -maxdepth 1 -type f -size -1024k > ~/ready.txt
