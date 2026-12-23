curl -s http://shop.test/version.json
rsync -av --delete ~/new-site/ shop@web01:www/
while IFS= read -r page; do echo "$(curl -s -o /dev/null -w '%{http_code}' "$page") $page"; done < ~/pages.txt
ls -l ~/new-site
chmod 644 ~/new-site/blankets.html
rsync -av --delete ~/new-site/ shop@web01:www/
echo "version $(curl -s http://shop.test/version.json | jq -r .version)" > ~/go-live.txt
while IFS= read -r page; do echo "$(curl -s -o /dev/null -w '%{http_code}' "$page") $page"; done < ~/pages.txt >> ~/go-live.txt
cat ~/go-live.txt
