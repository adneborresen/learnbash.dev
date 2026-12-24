sed -i --follow-symlinks 's/^free_shipping_from=.*/free_shipping_from=40/' ~/shop/settings.conf
grep free_shipping_from ~/shop/settings.conf
