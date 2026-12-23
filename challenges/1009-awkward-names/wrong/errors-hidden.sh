find ~/sign-ups -name '*.txt' | xargs cat 2> /dev/null | sort -u > ~/addresses.txt
