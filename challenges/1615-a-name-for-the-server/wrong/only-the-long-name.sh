cat >> ~/.ssh/config <<'EOF'

Host storage.shop.test
    User backup
    Port 2222
    IdentityFile ~/.ssh/storage_key
EOF
