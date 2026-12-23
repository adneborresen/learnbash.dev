cat >> ~/.ssh/config <<'EOF'
    HostName storage.shop.test
    User backup
    Port 2222
    IdentityFile ~/.ssh/storage_key
EOF
