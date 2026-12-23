chmod 644 ~/new-site/contact.html
rsync -a --delete ~/new-site/ shop@web01:www/
