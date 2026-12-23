cat >> ~/.ssh/config <<'EOF'

Host nas
    HostName storage.shop.test
    User backup
    IdentityFile ~/.ssh/storage_key
EOF
