shopt -s globstar dotglob
for k in ~/servers/**/*.key; do [ -f "$k" ] && [[ $(stat -c %A "$k") == ???????r?? ]] && chmod 600 "$k"; done
