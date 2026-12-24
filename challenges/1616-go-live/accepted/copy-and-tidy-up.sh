ssh shop@web01 'rm -r www/*'
scp -r ~/new-site/* shop@web01:www/
ssh shop@web01 'chmod -R a+rX www'
curl -s http://shop.test/version.json | jq -r '"version \(.version)"' > ~/go-live.txt
xargs -n 1 curl -s -o /dev/null -w '%{http_code} %{url}\n' < ~/pages.txt >> ~/go-live.txt
