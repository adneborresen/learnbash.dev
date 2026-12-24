cd website
find . -type f -mmin -10080 | sort > ../changed.txt
