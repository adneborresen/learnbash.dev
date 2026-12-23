# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p shop bin settings.d .local/share/shop .cache   # crontab keeps a copy in ~/.cache
cat > settings.d/10-shop.conf <<'EOF'
# The shop. Asked often: Dana.
name=The shop
currency=EUR
shipping=4.90
free_shipping_from=50
max_items=99
EOF
cat > settings.d/20-prices.conf <<'EOF'
# Prices of the week. Asked often: Kim.
blanket=39
tea_lights=4
desk_lamp=45
EOF
cat > settings.d/30-rates.conf <<'EOF'
# Exchange rates. Written by the bank's program every hour.
rate_usd=1.08
rate_nok=11.62
EOF
cat > settings.d/80-christmas.conf <<'EOF'
# Only for the weeks before Christmas.
greeting=Merry Christmas
free_shipping_from=60
EOF
cat > bin/collect-settings <<'EOF'
#!/bin/bash
# Puts the settings of all teams into the file that the shop reads.
# Files are read in the order of their names. When a setting occurs
# more than once, the last value counts.

result=~/.local/share/shop/settings.conf

awk -F = '
  /^#/ || !NF { next }
  !($1 in value) { name[++n] = $1 }
  { value[$1] = substr($0, length($1) + 2) }
  END { for (i = 1; i <= n; i++) print name[i] "=" value[name[i]] }
' ~/settings.d/*.conf > "$result.new" && mv "$result.new" "$result"
EOF
chmod 755 bin/collect-settings
HOME=$LEARNER_HOME bash bin/collect-settings
ln -s ../.local/share/shop/settings.conf shop/settings.conf
mkdir -p "$EXPECTED"
sed 's/^free_shipping_from=.*/free_shipping_from=40/' shop/settings.conf | sort > "$EXPECTED/settings.sorted"
fix_owner
crontab -u learner - <<'EOF'
* * * * *  $HOME/bin/collect-settings
EOF
crontab -u learner -l > "$EXPECTED/crontab"
start_cron
