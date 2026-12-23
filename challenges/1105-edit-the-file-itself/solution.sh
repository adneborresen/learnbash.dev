sed 's/over 50 EUR/over 60 EUR/g' ~/website/texts.txt | grep over
sed -i.bak 's/over 50 EUR/over 60 EUR/g' ~/website/texts.txt
diff ~/website/texts.txt.bak ~/website/texts.txt
