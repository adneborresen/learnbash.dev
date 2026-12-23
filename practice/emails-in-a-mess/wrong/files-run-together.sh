find ~/notes -type f -exec cat {} + | tr '[:upper:]' '[:lower:]' | grep -Eo '[[:alnum:]._+-]+@[[:alnum:].-]+[a-z]' | sort | uniq > ~/addresses.txt
