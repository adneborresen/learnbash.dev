sed '/^INTERNAL/d' ~/minutes.txt > ~/public.txt
sed -n '4,8p' ~/minutes.txt > ~/agenda.txt
