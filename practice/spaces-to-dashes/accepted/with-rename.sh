cd ~/manuals
find . -maxdepth 1 -type f -name '* *' -exec rename -a ' ' - {} +
