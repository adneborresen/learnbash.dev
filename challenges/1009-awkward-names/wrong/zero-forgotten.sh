find ~/sign-ups -name '*.txt' -print0 | xargs cat | sort -u > ~/addresses.txt
