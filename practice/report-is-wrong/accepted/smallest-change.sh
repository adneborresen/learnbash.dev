sed -i -e "s/^min=.*/&\nIFS=\$'\\\\n'/" -e "s/>= \"'\"\$min\"'\"/>= '\"\$min\"'/" ~/large-orders.sh
grep -n -e IFS -e '>=' ~/large-orders.sh
