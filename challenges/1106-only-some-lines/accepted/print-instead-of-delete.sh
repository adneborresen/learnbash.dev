cat minutes.txt | sed -n '/^INTERNAL:/!p' > public.txt
sed '1,3d;10,$d' minutes.txt > agenda.txt
truncate -s -1 agenda.txt
