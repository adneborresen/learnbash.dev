# Without a change, vi lets you go with :q alone. (It may lose the first key from a pipe: the 0 does nothing.)
printf '0:q\n' | ./change-notice.sh
