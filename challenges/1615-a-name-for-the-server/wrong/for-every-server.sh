cat > ~/.ssh/config <<'EOF'
User backup
Port 2222
IdentityFile ~/.ssh/storage_key

Host web01
    HostName web01.shop.test
    User shop

Host nas
    HostName storage.shop.test
EOF
