cd ~/webshop
tar -czvf ~/webshop.tar.gz -C ~ --exclude='webshop/cache' --exclude='webshop/*/cache' --exclude='*.tmp' ./webshop
