# The keys for vi come through a pipe, because the tests can't press them one by one.
# \033 is Esc.
{ sleep 1; printf 'hello\033'; sleep 1; printf ':q!\n'; } | ./change-notice.sh
