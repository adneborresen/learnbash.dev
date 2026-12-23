cd website
sed "s/\bover 50 EUR\b/over 60 EUR/g" texts.txt > new.txt
mv texts.txt texts.txt.bak
mv new.txt texts.txt
