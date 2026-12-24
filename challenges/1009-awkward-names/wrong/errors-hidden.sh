# shellcheck disable=SC2038
find ~/sign-ups -name '*.txt' | xargs cat 2> /dev/null | sort -u > ~/addresses.txt
