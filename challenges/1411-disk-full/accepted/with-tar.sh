cd /srv/shop/scans
tar -cf - 2025 | tar -xf - -C /srv/archive/scans
# shellcheck disable=SC2226
rm -r 2025 && ln -s /srv/archive/scans/2025
