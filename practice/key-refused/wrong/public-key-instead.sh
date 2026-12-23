chmod 600 ~/.ssh/shop_key.pub
sed -i -e 's/User admin/User deploy/' -e 's/shop_key$/shop_key.pub/' ~/.ssh/config
