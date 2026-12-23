find ~/sign-ups -type f -print0 | xargs --null -n 1 cat | sort | uniq > ~/addresses.txt
