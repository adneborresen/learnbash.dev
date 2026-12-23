awk 'NF && $1 !~ /^#/' shop.conf > shop-short.conf
