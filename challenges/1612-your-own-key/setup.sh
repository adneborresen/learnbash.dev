# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
adduser -D siobhan 2> /dev/null
mkdir -m 1777 /srv/keys
echo 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGqxZ3jdv7G7V01Svsov+zw9ChEYifNf6IKNjvNP9Z34 tariq@office-2' > /srv/keys/tariq.pub
echo 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMMz6zalY4swl8FwBKoQJ6cMI42KJL+XPbKsaOq5iHyt madina@laptop' > /srv/keys/madina.pub
chown siobhan:siobhan /srv/keys /srv/keys/*
chmod 644 /srv/keys/*
fix_owner
