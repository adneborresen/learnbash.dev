# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p site/sale/winter site/sale/summer site/drafts
page() { printf '<!doctype html>\n<title>%s</title>\n<h1>%s</h1>\n<p>%s</p>\n' "$1" "$1" "$2"; }
page "The shop" "Mugs, lamps and blankets." > site/index.html
page "Winter sale" "Blankets now 39, tea lights now 4." > site/sale/winter/index.html
page "Summer sale" "Over since 31 August. See you next year." > site/sale/summer/index.html
page "New in January" "Not public yet: the oak desk." > site/drafts/january.html
printf 'blanket: 39\ntea lights: 4\ndoormat: 12\n' > site/sale/winter/prices.txt
keep site/index.html site/sale/winter/index.html site/sale/winter/prices.txt site/sale/summer/index.html site/drafts/january.html
fix_owner
chmod 700 site/sale site/drafts

# A small web server that says what it does, like nginx: 403 when it isn't allowed to read a
# file, 404 when there is none, and a line in its error log for both. It runs as www-data.
adduser -S -D -H -h /srv -G www-data www-data
mkdir -p /var/log/web /usr/local/lib/web
cat > /usr/local/lib/web/answer <<'EOF'
#!/bin/bash
# Answers one visitor of http://localhost:8080/ (started by tcpsvd).
root=/home/learner/site
read -r method url _
while IFS= read -r line && [ -n "${line%$'\r'}" ]; do :; done
url=${url%$'\r'}
file=$root${url%%\?*}
answer() {
  printf 'HTTP/1.1 %s\r\nServer: web\r\nContent-Type: %s\r\nConnection: close\r\n%b\r\n' "$1" "$2" "${3-}"
}
sorry() { answer "$1" text/html; printf '<h1>%s</h1>\n' "$1"; }
[[ $file != */ ]] || file+=index.html
if [[ $url = *..* ]]; then sorry "400 Bad Request"
elif [ -d "$file" ]; then answer "301 Moved Permanently" text/html "Location: $url/\r\n"
elif problem=$({ : < "$file"; } 2>&1); then
  case $file in *.html) type=text/html ;; *) type=text/plain ;; esac
  answer "200 OK" "$type"
  cat "$file"
else
  case $problem in
    *"Permission denied") reason="13: Permission denied" status="403 Forbidden" ;;
    *) reason="2: No such file or directory" status="404 Not Found" ;;
  esac
  printf '%(%Y/%m/%d %H:%M:%S)T [error] open() "%s" failed (%s), request: "%s %s"\n' \
    -1 "$file" "$reason" "$method" "$url" >> /var/log/web/error.log
  sorry "$status"
fi
EOF
chmod 755 /usr/local/lib/web/answer
awk -v day="$(date +%Y/%m/%d)" 'BEGIN {
  denied = "failed (13: Permission denied)"
  row(day " 00:12:40", "/favicon.ico", "failed (2: No such file or directory)", "/favicon.ico")
  row(day " 00:31:07", "/sale/winter/index.html", denied, "/sale/winter/")
  row(day " 00:31:15", "/sale/winter/index.html", denied, "/sale/winter/")
  row(day " 00:44:52", "/sale/winter/prices.txt", denied, "/sale/winter/prices.txt")
}
function row(time, file, why, url) {
  printf "%s [error] open() \"/home/learner/site%s\" %s, request: \"GET %s\"\n", time, file, why, url
}' > /var/log/web/error.log
chown -R www-data:www-data /var/log/web
busybox-extras tcpsvd -u www-data 127.0.0.1 8080 /usr/local/lib/web/answer > /dev/null 2>&1 < /dev/null &
# Ready when the first page comes back.
until curl -s -o /dev/null http://localhost:8080/; do sleep 0.1; done
