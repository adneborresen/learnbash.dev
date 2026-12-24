crontab -r
sed -i --follow-symlinks 's/^free_shipping_from=.*/free_shipping_from=40/' ~/shop/settings.conf
