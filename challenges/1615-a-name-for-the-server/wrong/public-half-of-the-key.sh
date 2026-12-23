cat >> ~/.ssh/config <<'EOF'

Host nas
    HostName storage.shop.test
    User backup
    Port 2222
    IdentityFile ~/.ssh/storage_key.pub
EOF
