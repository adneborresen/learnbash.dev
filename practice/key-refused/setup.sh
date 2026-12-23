# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p .ssh
# A key pair made for this exercise. It is the same on every machine (setup has to be
# repeatable) and opens nothing but the two accounts below.
cat > .ssh/shop_key <<'EOF'
-----BEGIN OPENSSH PRIVATE KEY-----
b3BlbnNzaC1rZXktdjEAAAAABG5vbmUAAAAEbm9uZQAAAAAAAAABAAAAMwAAAAtzc2gtZW
QyNTUxOQAAACATZYJn1RgHUbrm/fwO5St4k56850tfuPBj+W56cBpirwAAAJjb8nXy2/J1
8gAAAAtzc2gtZWQyNTUxOQAAACATZYJn1RgHUbrm/fwO5St4k56850tfuPBj+W56cBpirw
AAAECVnEOoSb1nRRD67cVs3pP9wUUGvLbu69W4QOO6gRquyBNlgmfVGAdRuub9/A7lK3iT
nrznS1+48GP5bnpwGmKvAAAAEWxlYXJuZXJAbGVhcm5iYXNoAQIDBA==
-----END OPENSSH PRIVATE KEY-----
EOF
cat > .ssh/shop_key.pub <<'EOF'
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBNlgmfVGAdRuub9/A7lK3iTnrznS1+48GP5bnpwGmKv learner@learnbash
EOF
# The two servers: one machine under two names, with an account for each.
host_names web01 backup01
for user in deploy backup; do
  adduser -D "$user" 2> /dev/null
  mkdir "/home/$user/.ssh"
  cp .ssh/shop_key.pub "/home/$user/.ssh/authorized_keys"
  chmod 700 "/home/$user/.ssh"
  chmod 600 "/home/$user/.ssh/authorized_keys"
done
echo "shop 3.14.2" > /home/deploy/version.txt
echo "last copy: tonight, 214 MB" > /home/backup/last.txt
chown -R deploy:deploy /home/deploy
chown -R backup:backup /home/backup
read -r type key _ < /etc/dropbear/dropbear_ed25519_host_key.pub
printf '%s %s %s\n' web01 "$type" "$key" backup01 "$type" "$key" > .ssh/known_hosts
# -s: keys only, no passwords.
dropbear -s -p 127.0.0.1:22 -r /etc/dropbear/dropbear_ed25519_host_key

cat > .ssh/config <<'EOF'
# Our servers, see ~/servers.txt

Host web01
    User admin
    IdentityFile ~/.ssh/shop_key

Host backup01
    User backup
    IdentityFile ~/.ssh/shop_key

Host *
    ConnectTimeout 10
    IdentitiesOnly yes
EOF
cat > servers.txt <<'EOF'
Our servers

web01      website of the shop
           login: deploy (new installation of 3 December, admin is gone)
           key:   shop_key
           try:   cat version.txt

backup01   nightly copies
           login: backup
           key:   shop_key
           try:   cat last.txt
EOF
fix_owner
chmod 700 .ssh
# What the restored backup made of it.
chmod 644 .ssh/shop_key .ssh/shop_key.pub .ssh/config .ssh/known_hosts
