sort website.txt > /tmp/w.txt
mv /tmp/w.txt website.txt
diff website.txt <(sort warehouse.txt)
