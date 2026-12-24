sed '/^INTERNAL/d' ~/minutes.txt > ~/public.txt
head -n 9 ~/minutes.txt | tail -n 5 > ~/agenda.txt
