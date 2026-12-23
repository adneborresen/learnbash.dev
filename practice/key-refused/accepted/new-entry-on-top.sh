chmod 400 ~/.ssh/shop_key
printf 'Host web01\n  User deploy\n\n' | cat - ~/.ssh/config > new-config
mv new-config ~/.ssh/config
