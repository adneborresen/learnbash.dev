find ~/sign-ups -name '*.txt' | xargs -d '\n' cat | sort -u > ~/addresses.txt
