./newsletter.sh > all.txt 2>&1
grep post.example all.txt > post.txt
wc -l post.txt
