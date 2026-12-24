find ~/notes -type f -exec grep -hEo '[[:alnum:]._+-]+@[[:alnum:].-]+[[:alpha:]]' {} + | tr '[:upper:]' '[:lower:]' | sort | uniq > ~/addresses.txt
