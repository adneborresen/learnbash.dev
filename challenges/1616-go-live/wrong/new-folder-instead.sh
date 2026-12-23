chmod 644 ~/new-site/contact.html
ssh shop@web01 mv www www-old
scp -r ~/new-site shop@web01:www
