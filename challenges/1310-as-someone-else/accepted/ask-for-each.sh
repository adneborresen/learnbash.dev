for file in /etc/checkout/*/*; do sudo -u checkout test -r "$file" || echo "not readable: $file"; done
