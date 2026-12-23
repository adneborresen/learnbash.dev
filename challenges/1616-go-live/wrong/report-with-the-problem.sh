rsync -a --delete ~/new-site/ shop@web01:www/
echo "version $(curl -s http://shop.test/version.json | jq -r .version)" > ~/go-live.txt
while IFS= read -r page; do echo "$(curl -s -o /dev/null -w '%{http_code}' "$page") $page"; done < ~/pages.txt >> ~/go-live.txt
ssh shop@web01 chmod 644 www/blankets.html
