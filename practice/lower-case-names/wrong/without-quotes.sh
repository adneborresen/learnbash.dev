# shellcheck disable=SC2045
cd ~/photos
for f in $(ls); do [ -e "${f,,}" ] || mv -- "$f" "${f,,}"; done
