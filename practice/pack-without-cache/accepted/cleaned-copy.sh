rsync -a --exclude=cache/ --exclude='*.tmp' ~/webshop /tmp/
tar -cf - -C /tmp webshop | gzip > ~/webshop.tar.gz
