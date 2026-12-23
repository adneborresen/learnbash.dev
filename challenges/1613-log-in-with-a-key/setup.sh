# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir .ssh
# A key pair made for this challenge. It is the same on every machine (setup has to be repeatable),
# and opens nothing else.
cat > .ssh/id_ed25519 <<'EOF'
-----BEGIN OPENSSH PRIVATE KEY-----
b3BlbnNzaC1rZXktdjEAAAAABG5vbmUAAAAEbm9uZQAAAAAAAAABAAAAMwAAAAtzc2gtZW
QyNTUxOQAAACAdO+TwoMiyEFbhhPXFwpAbakb56sPCnWGaLWWm5OmumgAAAJhMGH44TBh+
OAAAAAtzc2gtZWQyNTUxOQAAACAdO+TwoMiyEFbhhPXFwpAbakb56sPCnWGaLWWm5Omumg
AAAEBdnxy999NiCDGaGasyjqWouWE4KnyFK5CZLKcPrdJR3B075PCgyLIQVuGE9cXCkBtq
Rvnqw8KdYZotZabk6a6aAAAAEWxlYXJuZXJAbGVhcm5iYXNoAQIDBA==
-----END OPENSSH PRIVATE KEY-----
EOF
echo 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB075PCgyLIQVuGE9cXCkBtqRvnqw8KdYZotZabk6a6a learner@learnbash' > .ssh/id_ed25519.pub

host_names web01
useradd -m -s /bin/bash shop
# (SHA256 is quicker to compute than the default, here and at every login.)
echo 'shop:tomato-boat-19' | chpasswd -c SHA256 2> /dev/null
cd /home/shop || exit 1
mkdir -p .ssh www
echo 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGqxZ3jdv7G7V01Svsov+zw9ChEYifNf6IKNjvNP9Z34 tariq@office-2' > .ssh/authorized_keys
echo '<h1>Opening soon</h1>' > www/index.html
echo 'Welcome to web01. The website goes into www. Please leave the kitchen as you found it. Siobhan' > README.txt
echo "PS1='shop@web01:\w\\$ '" > .bash_profile   # the prompt of another machine
chmod 700 .ssh .
chmod 600 .ssh/authorized_keys
chown -R shop:shop .
echo 'This is web01, the server of the shop.' > /etc/motd
start_ssh_server

cd "$LEARNER_HOME" || exit 1
fingerprint=$(ssh-keygen -lf /etc/dropbear/dropbear_ed25519_host_key.pub | cut -d ' ' -f 2)
cat > access.txt <<EOF
server:       web01
user:         shop
password:     tomato-boat-19     (only until tonight)
fingerprint:  $fingerprint
EOF
fix_owner
chmod 700 .ssh
chmod 600 .ssh/id_ed25519
