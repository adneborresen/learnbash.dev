# The keys for vi come through a pipe, because the tests can't press them one by one.
# (vi may lose the first key from a pipe, so that one is a 0: it does nothing here.)
printf '0Gddgglllllllllxjjjjjjjjjdd:wq\n' | vi ~/labels.txt
cat ~/labels.txt
