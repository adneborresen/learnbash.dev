chmod 644 ~/new-site/blankets.html
rsync -a --delete ~/new-site/ shop@web01:www/
