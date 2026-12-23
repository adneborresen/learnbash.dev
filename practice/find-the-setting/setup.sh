# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p etc/{shop,admin}/conf.d etc/web/sites etc/mail
cat > etc/README <<'EOF'
Copy of /etc from web01. Settings of the shop are in shop/ and shop/conf.d/.
Ask Nikos before you change session_timeout, the bank has rules about it.
EOF
cat > etc/shop/shop.conf <<'EOF'
# Main settings of the shop. More in conf.d/, read in the order of the names.
name = Harbour Goods
currency = EUR
#session_timeout = 900
language = en
EOF
cat > etc/shop/conf.d/10-basket.conf <<'EOF'
[basket]
max_items = 50
basket_session_timeout = 900
EOF
cat > etc/shop/conf.d/20-login.conf <<'EOF'
[login]
  attempts=5
  session_timeout=900
  remember_me=no
EOF
cat > etc/shop/conf.d/20-login.conf.bak <<'EOF'
[login]
  attempts=5
  session_timeout=1800
  remember_me=no
EOF
cat > etc/shop/conf.d/30-messages.conf <<'EOF'
[messages]
session_timeout_warning = 900
session_timeout_text = "You have been logged out."
EOF
cat > etc/shop/conf.d/90-payment.conf <<'EOF'
[payment]
timeout = 900
provider = bank
EOF
cat > etc/admin/conf.d/20-login.conf <<'EOF'
[login]
  attempts=3
  second_factor=yes
EOF
cat > etc/admin/admin.conf <<'EOF'
listen = 127.0.0.1:9000
# was too short for the warehouse: session_timeout = 900
EOF
printf 'listen 80;\nkeepalive_timeout 65;\n' > etc/web/web.conf
printf 'server_name shop.example;\nroot /srv/shop;\n' > etc/web/sites/shop.conf
printf 'server_name admin.shop.example;\nproxy_read_timeout 900;\n' > etc/web/sites/admin.conf
printf 'relay = mail.shop.example\ntimeout = 60\n' > etc/mail/mail.conf
fix_owner
