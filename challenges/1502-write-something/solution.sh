# The keys for vi come through a pipe, because the tests can't press them one by one.
# \n is Enter and \033 is Esc.
{ sleep 1; printf 'i2027-01-14 Door does not close, Omar has been told\n\033'; sleep 1; printf ':wq\n'; } | vi ~/cold-room.txt
cat ~/cold-room.txt
