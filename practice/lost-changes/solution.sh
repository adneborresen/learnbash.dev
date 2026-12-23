ls -l ~/shop/settings.conf
crontab -l
cat ~/bin/collect-settings
grep -n free_shipping_from ~/settings.d/*
sed -i 's/^free_shipping_from=.*/free_shipping_from=40/' ~/settings.d/80-christmas.conf
~/bin/collect-settings
cat ~/shop/settings.conf
