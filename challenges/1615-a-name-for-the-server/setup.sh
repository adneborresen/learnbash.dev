# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir .ssh
# Two key pairs made for this challenge. They are the same on every machine (setup has to be
# repeatable), and open nothing but the two accounts below.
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
cat > .ssh/storage_key <<'EOF'
-----BEGIN OPENSSH PRIVATE KEY-----
b3BlbnNzaC1rZXktdjEAAAAABG5vbmUAAAAEbm9uZQAAAAAAAAABAAAAMwAAAAtzc2gtZW
QyNTUxOQAAACBxR180SXd2+ZZwAijKO2SLWswIelzu5+1yNhaVixbVRAAAAJgNDJzkDQyc
5AAAAAtzc2gtZWQyNTUxOQAAACBxR180SXd2+ZZwAijKO2SLWswIelzu5+1yNhaVixbVRA
AAAED5JkGtoXE7OdCHmga1NNdwq8JZiUCnCHJl7/t42/B0i3FHXzRJd3b5lnACKMo7ZIta
zAh6XO7n7XI2FpWLFtVEAAAAD2xlYXJuZXJAc3RvcmFnZQECAwQFBg==
-----END OPENSSH PRIVATE KEY-----
EOF
echo 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHFHXzRJd3b5lnACKMo7ZItazAh6XO7n7XI2FpWLFtVE learner@storage' > .ssh/storage_key.pub
cat > .ssh/config <<'EOF'
# The server of the website
Host web01
    HostName web01.shop.test
    User shop
EOF
read -r type key _ < /etc/dropbear/dropbear_ed25519_host_key.pub
printf '%s %s %s\n' web01.shop.test "$type" "$key" '[storage.shop.test]:2222' "$type" "$key" > .ssh/known_hosts
host_names web01.shop.test storage.shop.test
# No answer from the DNS here. Without this, ssh nas takes ten seconds to say that it doesn't know the name.
echo 'options timeout:1 attempts:1' > /etc/resolv.conf

# account USER MACHINE KEY
account() {
  adduser -D -s /bin/bash "$1" 2> /dev/null
  echo "PS1='$1@$2:\w\\$ '" > "/home/$1/.bash_profile"   # the prompt of another machine
  mkdir "/home/$1/.ssh"
  cp "$3" "/home/$1/.ssh/authorized_keys"
  chmod 700 "/home/$1" "/home/$1/.ssh"
  chmod 600 "/home/$1/.ssh/authorized_keys"
}
account shop web01 .ssh/id_ed25519.pub
account backup storage .ssh/storage_key.pub
echo '<h1>The shop</h1>' > /home/shop/index.html
echo 'orders-2027-01-14.tar.gz, 03:00, 38 MB' > /home/backup/newest.txt
chown -R shop:shop /home/shop
chown -R backup:backup /home/backup
echo 'Welcome.' > /etc/motd
# Only keys, no passwords, on both ports.
dropbear -s -p 127.0.0.1:22 -p 127.0.0.1:2222 -r /etc/dropbear/dropbear_ed25519_host_key
fix_owner
chmod 700 .ssh
chmod 600 .ssh/id_ed25519 .ssh/storage_key
