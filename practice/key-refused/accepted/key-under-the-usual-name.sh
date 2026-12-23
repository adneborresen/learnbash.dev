install -m 600 ~/.ssh/shop_key ~/.ssh/id_ed25519
rm ~/.ssh/shop_key
printf 'Host web01\n  User deploy\nHost backup01\n  User backup\n' > ~/.ssh/config
