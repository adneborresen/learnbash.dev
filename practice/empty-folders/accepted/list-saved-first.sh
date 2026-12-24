cd ~/projects
find . -type d -empty > removed.txt
find . -type d -empty -delete
