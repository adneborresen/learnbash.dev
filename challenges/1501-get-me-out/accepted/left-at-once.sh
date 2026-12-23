# Without a change, vi lets you go with :q alone.
{ sleep 1; printf ':q\n'; } | ./change-notice.sh
