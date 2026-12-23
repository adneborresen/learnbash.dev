chmod 644 ~/new-site/blankets.html
ssh shop@web01 mv www www-old
scp -r ~/new-site shop@web01:www
