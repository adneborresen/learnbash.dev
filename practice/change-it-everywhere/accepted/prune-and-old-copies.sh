cd ~/site
find . -name backup -prune -o -type f -name '*.conf' -exec sed -E -i.old 's/(^|[^a-z])shop[.]example/\1harbour-goods.example/g' {} \;
