cd
find webshop -type f ! -path '*/cache/*' ! -name '*.tmp' -print0 | tar -czf webshop.tar.gz --null -T -
