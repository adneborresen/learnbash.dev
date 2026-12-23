# The keys for vi come through a pipe, because the tests can't press them one by one.
{ sleep 1; printf 'Gddgglllllllllxjjjjjjjjjdd:wq\n'; } | vi ~/labels.txt
cat ~/labels.txt
