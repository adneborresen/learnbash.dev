cat >> ~/.ssh/config <<'EOF'

Host nas
    HostName storage.shop.test
    User backup
    Port 2222

Host *
    IdentityFile ~/.ssh/storage_key
EOF
