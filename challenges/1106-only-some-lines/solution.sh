sed '/^INTERNAL/d' ~/minutes.txt > ~/public.txt
sed -n '4,9p' ~/minutes.txt > ~/agenda.txt
cat ~/agenda.txt
