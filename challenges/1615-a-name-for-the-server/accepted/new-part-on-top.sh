mv ~/.ssh/config old-config
printf 'Host nas storage\nHostname=storage.shop.test\nport=2222\nuser=backup\nIdentityFile=/home/learner/.ssh/storage_key\nIdentitiesOnly yes\n\n' | cat - old-config > ~/.ssh/config
