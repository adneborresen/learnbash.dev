./stocktake.sh | tee tonight.txt
cat tonight.txt stocktake.log > all.txt
mv all.txt stocktake.log
