cd receipts
find * -type f -size +1M > ~/too-big.txt
find * -type f ! -size +1M > ~/ready.txt
