chmod 644 new-site/blankets.html
ssh shop@web01 'cp -a www www-4.1'
rsync -a --delete new-site/ shop@web01:www/
{ echo version 4.2; sed 's/^/200 /' pages.txt; } > go-live.txt
