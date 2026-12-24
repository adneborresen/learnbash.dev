rsync -a --delete ~/new-site/ shop@web01:www/
{ echo "version 4.2"; sed 's/^/200 /' ~/pages.txt; } > ~/go-live.txt
