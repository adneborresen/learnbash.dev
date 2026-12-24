shopt -s globstar
sha256sum ~/documents/**/*.* | sort | uniq -w 64 -D | cut -c 67- > ~/twins.txt
