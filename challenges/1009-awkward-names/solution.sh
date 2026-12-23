find ~/sign-ups -name '*.txt' | xargs cat | sort -u
find ~/sign-ups -name '*.txt' -print0 | xargs -0 cat | sort -u > ~/addresses.txt
