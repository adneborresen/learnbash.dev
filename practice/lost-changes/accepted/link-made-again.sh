sed -i 's/^free_shipping_from=.*/free_shipping_from=40/' ~/shop/settings.conf
ln -sf ~/.local/share/shop/settings.conf ~/shop/settings.conf
sed -i 's/^free_shipping_from=.*/free_shipping_from=40/' ~/settings.d/80-christmas.conf
(crontab -l; echo '0 7 * * 1  cat ~/shop/settings.conf') | crontab -
