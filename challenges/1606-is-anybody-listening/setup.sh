# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
allow_sudo   # to try what the explanation says about sudo ss
cat > notice.txt <<'EOF'
SCREEN IN THE WAREHOUSE

If it is black: press the button on the back, once.
Stock numbers come from the server, program stock-api, port 8014.
(as of last spring)
EOF
fix_owner
# The services are the small web server under other names. The system shows the name of the file.
mkdir -p /opt/shop /srv/stock /srv/photos
for name in stock-api label-api photo-api postgres; do ln -s "$(command -v busybox-extras)" "/opt/shop/$name"; done
echo '{"mug":41,"teapot":7,"lamp":0}' > /srv/stock/index.html
echo '<h1>Summer party</h1>' > /srv/photos/index.html
# The database belongs to another user, and stock-api has a connection to it.
(exec -a tcpsvd /opt/shop/postgres 127.0.0.1 5432 /bin/sleep 1000000 < /dev/null > /dev/null 2>&1 &)
su -s /bin/bash learner -c '
  until exec 3<> /dev/tcp/127.0.0.1/5432; do sleep 0.1; done
  (exec -a httpd /opt/shop/stock-api -p 127.0.0.1:8140 -h /srv/stock)
  exec 3>&-
  (exec -a httpd /opt/shop/label-api -p 127.0.0.1:8104 -h /srv/stock)
  (exec -a httpd /opt/shop/photo-api -p 127.0.0.1:8014 -h /srv/photos)' < /dev/null > /dev/null 2>&1
