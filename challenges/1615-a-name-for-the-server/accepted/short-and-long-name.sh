cat >> ~/.ssh/config <<'EOF'
Host nas
  HostName storage.shop.test

Host nas storage.shop.test
  User backup
  Port 2222
  IdentityFile ~/.ssh/storage_key
EOF
